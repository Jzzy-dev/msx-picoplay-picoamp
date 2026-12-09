// MSX PICOVERSE PROJECT
// pva_hal_pico.c - PicoVerse Audio Engine: I2S output and clock (RP2350, core 1).
//
// pico_audio_i2s (pico-extras) on PIO0 SM2 (SM0/SM1 run the MSX memory bus,
// PIO1 the I/O bus) with the PicoVerse 2350 DAC pins, as the Explorer MP3
// player uses them. Must run on core 1: the DMA completion IRQ is registered
// on the calling core and must never interrupt the core 0 bus loop.
//
// Never blocks: acquire returns NULL when every buffer is queued. When no
// buffer is queued pico_audio_i2s plays silence by itself.
//
// The producer buffers come from the engine arena, not from the heap: the
// LoadROM firmware has only about 15 KB of heap (3 KB with SDK 2.2.0 and GCC 13), and pico_malloc halts the
// core when an allocation fails (and with it the microSD card Nextor uses).
//
// This work is licensed under a "Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International
// License". https://creativecommons.org/licenses/by-nc-sa/4.0/

#include "pico/stdlib.h"
#include "pico/audio_i2s.h"
#include "hardware/dma.h"
#include "hardware/gpio.h"
#include "pico/util/buffer.h"
#include "hardware/structs/scb.h"
#include "hardware/sync.h"
#include "pva_internal.h"

#define PVA_I2S_DATA_PIN  29
#define PVA_I2S_BCLK_PIN  30   // LRCLK = BCLK + 1 = 31
#define PVA_I2S_MUTE_PIN  32   // high = muted
#define PVA_I2S_BUFFERS   5    // ~130 ms of 44.1 kHz audio queued
#define PVA_I2S_FRAMES    1152

static audio_format_t audio_format = {
    .sample_freq = 44100,
    .format = AUDIO_BUFFER_FORMAT_PCM_S16,
    .channel_count = 2,
};

static struct audio_buffer_format producer_format = {
    .format = &audio_format,
    .sample_stride = 4,
};

static struct audio_buffer_pool *pool;
static struct audio_buffer *current;

// audio_new_producer_pool() without the heap
static struct audio_buffer_pool *new_arena_pool(void)
{
    audio_buffer_pool_t *ac = pva_alloc(sizeof(audio_buffer_pool_t));
    audio_buffer_t *bufs = pva_alloc(PVA_I2S_BUFFERS * sizeof(audio_buffer_t));
    mem_buffer_t *mems = pva_alloc(PVA_I2S_BUFFERS * sizeof(mem_buffer_t));
    uint8_t *bytes = pva_alloc(PVA_I2S_BUFFERS * PVA_I2S_FRAMES * 4u);
    if (!ac || !bufs || !mems || !bytes)
        return NULL;
    for (int i = 0; i < PVA_I2S_BUFFERS; i++)
    {
        mems[i].size = PVA_I2S_FRAMES * 4u;
        mems[i].bytes = bytes + (size_t)i * PVA_I2S_FRAMES * 4u;
        mems[i].flags = 0;
        bufs[i].format = &producer_format;
        bufs[i].buffer = &mems[i];
        bufs[i].max_sample_count = PVA_I2S_FRAMES;
        bufs[i].sample_count = 0;
        bufs[i].next = (i != PVA_I2S_BUFFERS - 1) ? &bufs[i + 1] : NULL;
    }
    ac->type = ac_producer;
    ac->format = producer_format.format;
    ac->free_list_spin_lock = spin_lock_init(SPINLOCK_ID_AUDIO_FREE_LIST_LOCK);
    ac->free_list = bufs;
    ac->prepared_list_spin_lock = spin_lock_init(SPINLOCK_ID_AUDIO_PREPARED_LISTS_LOCK);
    ac->prepared_list = NULL;
    ac->prepared_list_tail = NULL;
    ac->connection = NULL;          // set by audio_i2s_connect()
    return ac;
}

bool pva_hal_audio_init(void)
{
    gpio_init(PVA_I2S_MUTE_PIN);
    gpio_set_dir(PVA_I2S_MUTE_PIN, GPIO_OUT);
    gpio_put(PVA_I2S_MUTE_PIN, 1);

    pool = new_arena_pool();
    if (!pool)
        return false;

    int dma = dma_claim_unused_channel(false);
    if (dma < 0)
        return false;
    dma_channel_unclaim((uint)dma);   // audio_i2s_setup claims it again

    struct audio_i2s_config cfg = {
        .data_pin = PVA_I2S_DATA_PIN,
        .clock_pin_base = PVA_I2S_BCLK_PIN,
        .dma_channel = (uint8_t)dma,
        .pio_sm = 2,
    };
    if (!audio_i2s_setup(&audio_format, &cfg))
        return false;
    if (!audio_i2s_connect(pool))
        return false;
    audio_i2s_set_enabled(true);
    return true;
}

void pva_hal_audio_mute(bool mute)
{
    gpio_put(PVA_I2S_MUTE_PIN, mute ? 1 : 0);
}

int16_t *pva_hal_audio_acquire(uint32_t *max_frames)
{
    if (!pool)
        return NULL;
    if (!current)
        current = take_audio_buffer(pool, false);
    if (!current)
        return NULL;
    *max_frames = current->max_sample_count;
    return (int16_t *)current->buffer->bytes;
}

void pva_hal_audio_commit(uint32_t frames, uint32_t sample_rate)
{
    if (!current)
        return;
    // pico_audio_i2s retunes the PIO clock when the producer rate changes
    if (sample_rate && audio_format.sample_freq != sample_rate)
        audio_format.sample_freq = sample_rate;
    current->sample_count = frames;
    give_audio_buffer(pool, current);
    current = NULL;
}

// ---------------------------------------------------------------- crashes
// A crash or a panic (pico_malloc out of heap, say) stops the core. Leave a
// note in the register window, which core 0 keeps serving, so the MSX side can
// tell what happened instead of only "no heartbeat".
static void pva_fault_note(uint8_t kind, uint32_t pc, const char *text)
{
    if (!pva_win) return;
    pva_win[PVA_R_FAULT_PC] = (uint8_t)pc;
    pva_win[PVA_R_FAULT_PC + 1] = (uint8_t)(pc >> 8);
    pva_win[PVA_R_FAULT_PC + 2] = (uint8_t)(pc >> 16);
    pva_win[PVA_R_FAULT_PC + 3] = (uint8_t)(pc >> 24);
    if (text)
        for (int i = 0; i < 63 && text[i]; i++) pva_win[PVA_R_FAULT_TEXT + i] = (uint8_t)text[i];
    pva_win[PVA_R_FAULT] = kind;
}

void __attribute__((used)) pva_fault_record(uint32_t *frame)
{
    pva_fault_note(1, frame[6], get_core_num() ? "HardFault on core 1" : "HardFault on core 0");
    for (;;) __asm volatile("wfe");
}

void __attribute__((naked)) pva_hardfault_entry(void)
{
    __asm volatile(
        "movs r0, #4\n"
        "mov r1, lr\n"
        "tst r0, r1\n"
        "beq 1f\n"
        "mrs r0, psp\n"
        "b pva_fault_record\n"
        "1:\n"
        "mrs r0, msp\n"
        "b pva_fault_record\n");
}

// FatFs takes the buffer for long file names from the heap with every call that has a
// path (ffconf.h: FF_USE_LFN 3; 1120 bytes with exFAT). The firmware's heap is what the
// other parts leave of the RAM, a few KB, and less with another SDK or compiler; when
// it is too small pico_malloc halts the core and no folder opens. So, while the engine
// runs, these buffers come from two pieces of its arena (the linker wraps FatFs's
// ff_memalloc/ff_memfree: -Wl,--wrap in CMakeLists.txt). Anything else goes to the heap.
#define FF_SLOT_SIZE    1152u
#define FF_SLOTS        2u
static uint8_t *ff_pool;
static bool     ff_used[FF_SLOTS];
void *__real_ff_memalloc(unsigned msize);
void  __real_ff_memfree(void *p);

void *__wrap_ff_memalloc(unsigned msize)
{
    if (ff_pool)
    {
        // a bigger one (dir_clear() asks for up to 32 KB to zero a new directory
        // cluster): NULL, never the heap, whose failure halts the core (the SDK's
        // malloc panics, "Out of memory"); FatFs then clears it sector by sector.
        // Cards with big clusters hit this whenever a directory grows.
        if (msize > FF_SLOT_SIZE) return NULL;
        uint32_t save = save_and_disable_interrupts();
        void *p = NULL;
        for (unsigned i = 0; i < FF_SLOTS && !p; i++)
            if (!ff_used[i]) { ff_used[i] = true; p = ff_pool + i * FF_SLOT_SIZE; }
        restore_interrupts(save);
        return p;               // (none free: NULL, FatFs goes without)
    }
    return __real_ff_memalloc(msize);
}

void __wrap_ff_memfree(void *p)
{
    uint8_t *q = p;
    if (ff_pool && q >= ff_pool && q < ff_pool + FF_SLOTS * FF_SLOT_SIZE)
    {
        ff_used[(size_t)(q - ff_pool) / FF_SLOT_SIZE] = false;
        return;
    }
    __real_ff_memfree(p);
}

// The heap. It is what the firmware's other parts leave of the RAM: about 15 KB with the
// SDK and compiler the firmware was made for, 3 KB with SDK 2.2.0 and GCC 13 (bigger code
// in RAM). newlib's malloc takes its memory in pieces of 4 KB, so with less than that the
// first malloc() fails, pico_malloc halts the core, and the engine never answers: the
// I2S library allocates its buffers when the engine starts. So the engine lends the heap
// 16 KB of its arena: when the usual place is full, _sbrk() (weak in the SDK) goes on there.
#define HEAP_EXT        (16u * 1024u)
static char *hx_base, *hx_cur, *hx_end;
static bool  hx_on;

void *_sbrk(int incr)
{
    extern char end, __StackLimit;
    static char *heap_end;
    if (!heap_end) heap_end = &end;
    if (!hx_on)
    {
        char *next = heap_end + incr;
        if (next >= &end && next <= &__StackLimit)
        {
            char *prev = heap_end;
            heap_end = next;
            return prev;
        }
        if (!hx_base || incr <= 0) return (void *)-1;
        hx_on = true;                   // from now on in the lent piece
    }
    char *next = hx_cur + incr;
    if (next < hx_base || next > hx_end) return (void *)-1;
    char *prev = hx_cur;
    hx_cur = next;
    return prev;
}

// The microSD library's crash handler (crash.c) halts in a breakpoint; ours
// leaves the note first. Installed by core 1 for the shared vector table.
void pva_hal_install_fault_handler(void)
{
    if (!ff_pool) ff_pool = pva_alloc(FF_SLOTS * FF_SLOT_SIZE);    // (first of the arena: before anything can fill it)
    if (!hx_base)
    {
        char *h = pva_alloc(HEAP_EXT);
        if (h) { hx_cur = h; hx_end = h + HEAP_EXT; hx_base = h; }
    }
    // straight into the (RAM) vector table: the SDK's exception_*_handler()
    // calls assert that no handler is installed yet, and crash.c has one
    uint32_t vtor = scb_hw->vtor;
    if (vtor < 0x20000000u || vtor >= 0x20082000u) return;     // not in SRAM: leave it
    uint32_t save = save_and_disable_interrupts();
    ((void (**)(void))vtor)[3] = pva_hardfault_entry;          // vector 3 = HardFault
    __dmb();
    restore_interrupts(save);
}

#ifdef PVA_PANIC_TRACE
// (PVA_PANIC_TRACE builds) The note's text: the message's first 11 letters, how much of
// the lent heap is taken ("h" and 4 hex digits), then the first 5 code addresses found
// on the stack above the panic, the callers that led to it (the first ones are panic()
// and pico_malloc themselves): look them up in loadrom.elf.map.
static void hex_put(char **o, uint32_t v, int n)
{
    while (n--) *(*o)++ = "0123456789ABCDEF"[(v >> (4 * n)) & 15];
}

static bool is_code(uint32_t v)
{
    return (v & 1) && ((v >= 0x10000000u && v < 0x10400000u) || (v >= 0x20000000u && v < 0x20082000u));
}

void __attribute__((used)) pva_panic(const char *fmt)
{
    uint32_t lr;
    __asm volatile("mov %0, lr" : "=r"(lr));
    char t[64], *o = t;
    for (int i = 0; i < 11 && fmt && fmt[i]; i++) *o++ = fmt[i];
    *o++ = ' ';
    *o++ = 'h';
    hex_put(&o, hx_base ? (uint32_t)(hx_cur - hx_base) : 0xFFFFu, 4);
    uint32_t *sp;
    __asm volatile("mov %0, sp" : "=r"(sp));
    int found = 0;
    for (int i = 0; i < 512 && found < 5 && (uint32_t)(sp + i) < 0x20082000u; i++)
    {
        uint32_t v = sp[i];
        if (!is_code(v)) continue;
        *o++ = ' ';
        hex_put(&o, v & ~1u, 8);
        found++;
    }
    *o = 0;
    pva_fault_note(2, lr, t);
    for (;;) __asm volatile("wfe");
}
#else
void __attribute__((used)) pva_panic(const char *fmt)
{
    uint32_t lr;
    __asm volatile("mov %0, lr" : "=r"(lr));
    pva_fault_note(2, lr, fmt);
    for (;;) __asm volatile("wfe");
}
#endif

uint32_t pva_hal_millis(void)
{
    return to_ms_since_boot(get_absolute_time());
}
