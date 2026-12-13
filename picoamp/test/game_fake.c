// game_fake.c - for the PICOAMP harness (z80_picoamp.c): the engine's game link
// (PVA_C_GAME, pva_game.c) without a cable or a PC. It answers as PicoAmp for Windows
// would: 20 games (pages of 16), START runs one, STOP stops it; every input that
// differs from the one before is printed ("[game] input ..."), so a test sees what
// the MSX's Game link page sent. Linked in place of pva_game.c.
#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include "pva_internal.h"

static uint8_t gen, ans[800], last_in[16];
static uint16_t ans_len;
static int running = -1;
static unsigned inputs;

#include <stdlib.h>
static unsigned answers;
// the K page's requests (8 KMENU, 9 KFILES), as PicoAmp for Windows answers them: a few items, the
// SCC's value changes, the game's list (20 entries: two answers of 16), Start
static uint8_t f_scc, f_play, f_bar, f_pcv, f_win;
static char f_game[40] = "None (BASIC)";
static size_t f_items(uint8_t *o)
{
    static const uint8_t ids[] = { 0, 2, 3, 4, 5, 10 };
    const char *v[] = { "", f_game, "(none)", "blueMSX", "MSX2+ - C-BIOS", f_scc ? "SCC" : "off" };
    size_t k = 0;
    o[k++] = (uint8_t)(f_play | 2);
    o[k++] = f_bar;
    o[k++] = f_pcv;
    o[k++] = sizeof ids;
    for (size_t i = 0; i < sizeof ids; i++) { o[k++] = ids[i]; strcpy((char *)o + k, v[i]); k += strlen(v[i]) + 1; }
    return k;
}
static void f_entry(int i, char *t)
{
    if (i == 0) strcpy(t, " None (BASIC)");
    else if (i == 1) strcpy(t, " [..] the folder above");
    else sprintf(t, " Game %02d.rom", i - 1);
}
static void answer(uint8_t op, const uint8_t *r, size_t n)
{
    const char *q = getenv("GAME_FAKE_QUIET");
    if (q && ++answers > (unsigned)atoi(q)) return;     // (the PC stops answering: the link firmware says so)
    char text[80];
    if (running >= 0) snprintf(text, sizeof text, "Game %02d (Fake).rom", running + 1);
    else snprintf(text, sizeof text, "20 games");
    size_t k = 0;
    ans[k++] = op;
    ans[k++] = running >= 0 ? PVA_GS_RUNNING : PVA_GS_IDLE;
    memcpy(ans + k, text, strlen(text) + 1);
    k += strlen(text) + 1;
    if (op == 8 && n >= 7)
    {
        uint8_t act = r[4], item = r[5], arg = r[6];
        // (GAME_FAKE_WINDOW=ms: then the window's own keys move its bar to Emulator and change the SCC)
        const char *w = getenv("GAME_FAKE_WINDOW");
        if (w && !f_win && pva_hal_millis() >= (uint32_t)atoi(w)) { f_win = 1; f_bar = 4; f_pcv++; f_scc ^= 1; }
        if (act == 4) f_bar = item;
        if (act == 1 && item == 10) f_scc ^= 1;
        if (act == 2 && item == 0) f_play = 1;
        printf("[game] kmenu act %u item %u arg %u\n", act, item, arg);
        ans[k++] = act;
        k += f_items(ans + k);
    }
    if (op == 9 && n >= 5)
    {
        uint8_t act = r[1];
        unsigned index = r[3] | r[4] << 8, total = 20, sel = 0;
        printf("[game] kfiles act %u item %u index %u\n", act, r[2], index);
        if (act == 2)
        {
            if (index >= 2) { f_entry((int)index, f_game); memmove(f_game, f_game + 1, strlen(f_game)); ans[k++] = 1; goto done; }
            index = 0;      // (a folder: the same list)
        }
        if (act == 0) index = 0;
        ans[k++] = 0;
        ans[k++] = (uint8_t)total; ans[k++] = 0;
        ans[k++] = (uint8_t)sel; ans[k++] = 0;
        ans[k++] = (uint8_t)index; ans[k++] = 0;
        size_t nat = k++;
        strcpy((char *)ans + k, " C:/MSX Games"); k += 14;
        uint8_t c = 0;
        for (unsigned i = index; i < total && c < 16; i++, c++) { char t[40]; f_entry((int)i, t); strcpy((char *)ans + k, t); k += strlen(t) + 1; }
        ans[nat] = c;
    }
done:
    if (op == PVA_GQ_LIST)
    {
        unsigned first = n >= 3 ? (unsigned)(r[1] | r[2] << 8) : 0, count = n >= 4 ? r[3] : 16, here = 0;
        ans[k++] = 20;
        ans[k++] = 0;
        size_t at = k++;
        for (unsigned i = first; i < 20 && here < count; i++, here++)
        {
            int l = sprintf((char *)ans + k, i == 3 ? "Game %02u with a name that is far too long for the list.rom" : "Game %02u (Fake).rom", i + 1);
            k += (size_t)l + 1;
        }
        ans[at] = (uint8_t)here;
    }
    ans_len = (uint16_t)k;
    gen++;
}

int pva_game_cmd(const uint8_t *args)
{
    uint8_t n = args[0];
    const uint8_t *r = args + 1;
    if (n)
    {
        switch (r[0])
        {
        case PVA_GQ_INPUT:
            size_t k = n - 1 > 16 ? 16 : n - 1;     // (11 rows, 2 ports; then the mice, X, Y)
            if (n >= 14 && memcmp(last_in, r + 1, k))
            {
                memcpy(last_in, r + 1, k);
                printf("[game] input %u:", ++inputs);
                for (size_t i = 0; i < k; i++) printf(" %02X", r[1 + i]);
                printf(" (%u ms)\n", (unsigned)pva_hal_millis());
            }
            break;
        case PVA_GQ_START: running = r[1] | r[2] << 8; printf("[game] start %d\n", running); break;
        case 6:  // (the link firmware's hello)
            printf("[game] hello %02X %02X %02X fresh %d\n", r[1], r[2], r[3], n >= 5 ? r[4] : -1); break;
        case PVA_GQ_STOP: running = -1; printf("[game] stop\n"); break;
        }
        answer(r[0], r, n);
    }
    pva_reply_byte(1);
    pva_reply_byte(0);
    pva_reply_byte(gen);
    pva_reply_byte(0);
    pva_reply_byte((uint8_t)ans_len);
    pva_reply_byte((uint8_t)(ans_len >> 8));
    for (uint16_t i = 0; i < ans_len; i++) pva_reply_byte(ans[i]);
    return PVA_OK;
}

void pva_game_poll(void) { }
bool pva_usb_on(void) { return false; }
