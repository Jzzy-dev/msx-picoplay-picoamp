# Firmware changes

`loadrom-picoplay-picoamp.patch` holds our changes to Cristiano's LoadROM firmware and tool
(`2350/software/loadrom.pio` of [msx-picoverse-public](https://github.com/cristianoag/msx-picoverse-public)).
The engine itself is in `../engine/` (in the PicoVerse tree: `pico/loadrom/pvaudio/`); generated
files (`loadrom.bin`, `loadrom.exe`, `tool/src/loadrom.h`, `tool/src/picoamp_rom.h`) are left out
and made by the build.

What it changes:

* `pico/loadrom/loadrom.c`:
  * ROM type 22, `loadrom_sunrise_mapper_pva_sd()`: Nextor, the 1 MB mapper and the engine
    window (PicoPlay).
  * ROM type 23, `loadrom_picoamp()`: `PICOAMP.ROM` and the engine, no Nextor (PicoAmp);
    the ROM's 16 KB bank in page 1 is chosen at 6000h (as ASCII16).
  * The UART link to the ESP-01 for the engine (an IRQ ring), and core 1 running the engine.
  * The bus loop applies pending writes before it answers a read.
* The USB cable (PicoAmp's type only): `pva_hal_net_*` send the engine's ESP requests over
  the USB port (a TinyUSB CDC device, `pvaudio/pva_usb*.c`) when PicoAmp for Windows answers
  there, else over the UART; core 1 polls it. `tusb_config.h` has the device role next to the
  host one (each started by itself: `tuh_init(0)` for USB storage, a device in PicoAmp's
  type); the device stack runs from flash (`CMakeLists.txt`), and the engine's UART ring is
  the USB storage's read buffer (`storage/sunrise_ide.*`: `sunrise_usb_spare_buffer()`; the
  engine's types never start the USB host), so the RAM leaves the heap its room.
* The game link (engine 0.26, `pvaudio/pva_game.c` in `CMakeLists.txt`): over the same USB
  serial port, a request of its own (F0h) between the ESP requests; nothing new in `loadrom.c`.
* PicoTube in the same firmware (`PICOAMP-PICOTUBE.UF2`, see msx-picotube's `tools/dual_uf2.py`):
  `pva_app_switch()` (PVA_C_APP, PicoAmp's Y) checks that a PicoTube image sits 8 MB into the
  flash, leaves a mark in the watchdog's scratch registers 0 and 1 and restarts the chip;
  `app_boot_check()`, the first start-up step (`.preinit_array.00000`), finds the mark, clears
  it and starts PicoTube's reset code from its vector table (VTOR, MSP, reset handler).
* `pico/loadrom/CMakeLists.txt`: the engine's sources, the MP3 allocator dispatch
  (`audio/mp3_alloc_dispatch.*`, so the engine and the existing MP3 player share picomp3lib),
  and the SE-ONE emulation (`seone/`).
* `audio/emu2413.*`: `emu2413_spare_ram()` lends the engine the tables' RAM (stream buffers) while MSX-MUSIC is off.
* `storage/sunrise_sd.*`: the Sunrise IDE card task split into `sunrise_sd_init()` / `sunrise_sd_poll()`, so core 1 runs it next to the engine.
* `tool/src/loadrom.c`: the `-p1` and `-pa` options, ROM types 22 and 23, `PICOAMP.ROM` embedded
  (16 to 64 KB).
* The LoadROM tool manual: the new options.

Made against PicoVerse release `msx-picoverse-20261018`; it also applies to commit `d03ab87`
(2026-10-27), which `../assemble.sh` uses. To make it again from a PicoVerse tree that has the
changes (base = the PicoVerse commit it started from):

```sh
git diff --binary <base> -- 2350/software/loadrom.pio docs/msx-picoverse-2350-loadrom-tool-manual.en-us.md \
  ':!2350/software/loadrom.pio/pico/loadrom/pvaudio' ':!*/dist/loadrom.bin' ':!*/dist/loadrom.exe' \
  ':!*/tool/src/loadrom.h' ':!*/tool/src/picoamp_rom.h' > loadrom-picoplay-picoamp.patch
```

## The heap

The firmware's heap is what its other parts leave of the RAM: about 15 KB with the SDK and
compiler the PicoVerse firmware is made for (SDK 2.3.1, GCC 15.2), 3 KB with SDK 2.2.0 and
GCC 13.3. newlib's `malloc` takes memory in pieces of 4 KB and pico_malloc halts the core when
it gets none, so with a heap under 4 KB the engine stopped when it started (the I2S library
allocates its buffers) and PICOAMP said FOLDER NOT FOUND. Since engine 0.13 the engine does not
depend on that: it lends the heap 16 KB of its arena (`_sbrk` in `pva_hal_pico.c`) and gives
FatFs its long-file-name buffers from the arena too (the linker wraps `ff_memalloc` and
`ff_memfree`, see `CMakeLists.txt`).

## RAM: leave the heap room

The firmware's static RAM (the ROM cache, the audio emulators, the engine's
buffers) ends just under the heap's limit (0x20080000). When the engine
starts, the I2S output takes about 2.3 KB of the heap, and the C library
takes some more. With too little heap, `malloc()` panics on core 1 and the
MSX says "The engine does not answer". After a build, run
`./check-heap.sh <build dir>`: it wants 3 KB at least. Engine memory that
is only needed while a feature runs belongs in the arena, not in static
variables.
