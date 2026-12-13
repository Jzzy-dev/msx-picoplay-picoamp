# PicoPlay & PicoAmp for the MSX PicoVerse 2350

Music players for the [MSX PicoVerse 2350](https://github.com/cristianoag/msx-picoverse-public)
cartridge. The cartridge's RP2350 plays MP3 and WAV files from its microSD card and MP3 internet
radio over its ESP-01 itself. The MSX only browses, controls playback and draws.

![PICOAMP playing](picoamp/images/picoamp_playing.png)

<img width="3198" height="1801" alt="PicoAmp-cover-art-screen-saver2" src="https://github.com/user-attachments/assets/53fedc80-2391-41cb-940d-743776f02262" />

https://www.youtube.com/embed/hVLpiqQKfts?si=i2GK5ZjUDZk3-P4l

[![WhatsApp Image 2026 10 27 at 17.31.34 (1)](https://msx.pics/images/2026/10/27/WhatsApp-Image-2026-10-27-at-17.31.34-1.md.jpeg)](https://msx.pics/image/x5IYH) [![WhatsApp Image 2026 10 27 at 17.31.34 (2)](https://msx.pics/images/2026/10/27/WhatsApp-Image-2026-10-27-at-17.31.34-2.md.jpeg)](https://msx.pics/image/x5qvI)

<img width="1892" height="1286" alt="keys" src="https://github.com/user-attachments/assets/f7f9e4c0-214f-4276-9ebf-6b83d31da987" />


| What | For | What it is |
|------|-----|------------|
| **PicoVerse Audio Engine** | RP2350 firmware | Decoding (MP3/WAV), internet radio, the Radio Browser station directory, a 5-band equalizer, the spectrum/VU/scope data, the time of day, the place, the weather and forecast, news feeds and full articles from the internet, a sleep timer and a radio alarm, the settings file. The MSX talks to it through a 4 KB memory window |
| **PICOAMP** | MSX2 | A full-screen Winamp/MUBScope-style player: a 24-band spectrum analyser, oscilloscope, equalizer screen, full-screen pictures, station search, favourites, covers (from the file, its folder or online), a clock page (digital or analog, internet time, place, weather, sleep timer, alarm), an animated weather page, an 80-column news reader, a SCREEN 8 picture browser, slideshow and screensaver for JPEGs on the card (ROM), mouse, help page. Two builds: `PICOAMP.COM` (MSX-DOS 2 / Nextor) and `PICOAMP.ROM` (a cartridge ROM that boots straight into the player) |
| **PicoPlay** | SymbOS 4.0 | A windowed player with folders, play lists, internet radio, the station directory, favourites and an equalizer |
| **PVTEST** | MSX-DOS | A quick check of the cartridge from the prompt, and a small player |

| Clock (C): digital | Clock: analog |
|---|---|
| ![Digital clock](picoamp/images/picoamp_clock_digital.png) | ![Analog clock](picoamp/images/picoamp_clock_analog.png) |

| Weather (W) | News (T) |
|---|---|
| <img width="2000" height="1500" alt="WhatsApp Image 2026-10-30 at 15 24 11" src="https://github.com/user-attachments/assets/0310b504-c6c6-4eab-aabf-4a06c1766a72" /> | <img width="2000" height="1500" alt="WhatsApp Image 2026-10-30 at 13 08 34" src="https://github.com/user-attachments/assets/f1b99f3c-fd99-4abc-b139-31da34824565" /> |

| Markets monitor list | Markets monitor chart |
|---|---|
| <img width="2000" height="1500" alt="monitorlist" src="https://github.com/user-attachments/assets/3d35731a-bd0d-4243-967b-4882418674be" /> | <img width="2000" height="1500" alt="monitorchart" src="https://github.com/user-attachments/assets/e3e8494d-9413-4460-9b41-fb568b3bf1bc" /> |

| Album art in Player | Album art full screen (8) |
|---|---|
| <img width="1940" height="1077" alt="albumartGMinplayer" src="https://github.com/user-attachments/assets/f9548d79-87b0-4363-a985-586a295efe3e" /> | <img width="1788" height="1393" alt="albumartGMfullscreen" src="https://github.com/user-attachments/assets/6e9cab43-1431-47ba-baef-7b5dfe3cc10e" /> |

| Lyrics | Connected Spotify |
|---|---|
| <img width="2068" height="2262" alt="Picture1" src="https://github.com/user-attachments/assets/efd2d146-1bb1-4904-94c4-b3e852ee332e" /> | <img width="1195" height="1119" alt="PIcoAmpWinlyrics" src="https://github.com/user-attachments/assets/95dddcd8-2f98-4449-ae9b-a03dbd54854f" /> |

**v1.17**: **the game link's menu on the MSX.** **K** shows PicoAmp for Windows' whole game link
menu (the game, the machine, the emulator, the sound cartridges, the drives, the video options ...)
on the MSX itself, steered from its keyboard, as PicoLink does on the PC's screen; Start plays the
game on the PC with this MSX as its keyboard and joysticks, SELECT + STOP brings the menu back,
`< Back to PicoAmp` returns. Needs PicoAmp for Windows with the menu copy (its game link of
13 December 2026 or later). See `picoamp/README.md`, section Game link.

**v1.17**: **the game link's menu on the MSX.** **K** is now PicoLink's whole menu (the game, the
machine, the emulator, the sound cartridges, the drives, the video options ...) built into the MSX
page itself: moving through it is instant; PicoAmp for Windows gives the values, the lists and
starts the game, which then plays on the PC with this MSX as its keyboard and joysticks (SELECT +
STOP: the menu again; ESC in the menu: back to PicoAmp). Needs PicoAmp for Windows with the K
page's requests (its game link of 13 December 2026 or later). See `picoamp/README.md`, Game link.

**v1.16** (engine 0.26): **the game link.** **K** in `PICOAMP.ROM` lists the games in
[PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp)' games folder; Enter starts one
in the blueMSX emulator core inside PicoAmp for Windows (its window, full screen on the TV if wanted; picture and sound there), and this MSX is its keyboard and joystick
over the USB cable: the whole key matrix, about 60 times a second when it changes, and the
joysticks into the emulated joysticks. Hold SELECT and STOP to come back to the
list. A first step: the MSX1 as the game's screen comes next. See `picoamp/README.md`, section
Game link. PicoTube in `bin/picoamp-picotube*.uf2` is unchanged (1.14).
The link firmware that boots the MSX straight into it, with a menu on the PC (machine, sound
cartridges, drives, blueMSX or openMSX, mouse): [PicoLink](https://github.com/Jzzy-dev/msx-pico-link).

**v1.15** (engine 0.25): **bug fix: the freeze on cards with big clusters.** When a folder on
the card had to grow (a new cluster for its entries), FatFs asked for up to 32 KB to clear
that cluster; the engine passed the request to the heap instead of refusing it, and the
heap's failure halted the engine ("Out of memory"): the music stopped and PicoAmp crawled,
at every new song or radio stream. Cards with small clusters got away with it, cards with
big clusters (large cards) never did. Found on TTW's MSX turbo R (FS-A1GT), but not turbo R
specific. FatFs now clears such a cluster sector by sector. Also: a diagnostic build of the
ROM (`-DDIAG`, see Building) with a status line, and a panic note that names its callers
(`PVA_PANIC_TRACE`). Thanks to TTW for the testing and the videos.

**v1.14** (engine 0.24): **AAC.** `.AAC` (ADTS) and `.M4A` files on the card play as songs,
with their tags, length, seeking and an M4A's cover; AAC and AAC+ internet radio stations
play, and the station directory now lists them too (before: MP3 only). AAC+ (HE-AAC) plays its
base layer, at half the sample rate (no SBR). M4A from a music server is not supported yet; ADTS
AAC is. PicoPlay (SymbOS) gets the same through the engine. The decoder is the Helix AAC
decoder (`engine/helixaac`, RealNetworks RPSL/RCSL). And PicoTube 1.14 in
`bin/picoamp-picotube*.uf2`: the bigger pictures, AAC sound, pages and sorting in PicoAmp for
Windows' folders, and E to make a YouTube video again.

**v1.13** (engine 0.23): in step with PicoTube 1.13. The firmware that holds both
(`bin/picoamp-picotube*.uf2`) now has PicoTube 1.13: YouTube previews, the history,
favourites, covers, the queue and playlists. PicoAmp's own side is as in v1.10; from now on
PicoAmp and PicoTube share their version numbers.

**v1.10** (engine 0.23): PicoTube in the same firmware. `bin/picoamp-picotube_wifi.uf2` (with
the ESP-01) and `bin/picoamp-picotube.uf2` hold PicoAmp and
[PicoTube](https://github.com/Jzzy-dev/msx-picotube), the MSX2 video player: **Y** restarts
the cartridge as PicoTube, PicoTube's **A** comes back. The screen goes dark for about 2
seconds, then the MSX resets into the other one; switching off and on starts PicoAmp.

**v1.9** (engine 0.22): the USB cable. With a USB cable from the PicoVerse to the PC,
[PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp) is PicoAmp's network instead
of the ESP-01: radio, covers, lyrics, news, markets, weather, Sonos, Network and the MSX
link over the PC's own network (https too), about six times as fast. Pull the cable and the
ESP-01 takes over again; without an ESP-01 the cable alone does it. See `picoamp/README.md`,
section The USB cable.

**v1.8** (engine 0.21): Network. The root's **Network** folder plays the music of the other
computers in the house as folders: PicoAmp for Windows' music folder, and the UPnP / DLNA
media servers of the network (a NAS, Windows Media Player's sharing, Plex, Jellyfin,
MiniDLNA ...). MP3 and WAV, streamed over the ESP-01, with their length, the seek bar and
seeking; the next song of the folder at a song's end. See `picoamp/README.md`, section
Network. And the MSX's own accented letters (engine 0.20): é ü ñ Ä Ö ... in titles, lists
and the news, as the MSX's international font has them.

**v1.7** (engine 0.19; tried on a PicoVerse 2350 with Sonos speakers): Sonos. **Internet radio/Sonos** finds
the Sonos speakers in the network (over the ESP-01) and lists the rooms; Enter makes the
MSX the screen and remote of one, as the MSX link does for the PC, without a PC: the song,
its time, playing or paused, the cover, the lyrics (L), and SPACE, N, P, seeking, shuffle,
repeat, the volume and mute go to the room. The sound stays on the speakers. See
`picoamp/README.md`, section Sonos. (PicoAmp for Windows and PicoAmp for the web have
Sonos too.)

**v1.6** (engine 0.18; tried on a PicoVerse 2350 as the cartridge ROM with PicoAmp for Windows):
the MSX link. With [PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp) on a PC in the
same network, the MSX becomes the screen and remote of what the PC plays (Spotify, the Media
Player or another player it follows, or its own files and stations): the song, its time and
seek bar, the cover, the bars in step with the PC, and **L** a lyrics page whose lines light
up as they are sung (from LRCLIB, through the PC). Pause, next, previous, seek, shuffle,
repeat, volume and mute go to the PC. Or the PC's sound plays on the MSX as an internet
radio station. **L** shows the lyrics of the MSX's own music too: a file on the card or an internet
radio station's song, from LRCLIB over the WiFi. See `picoamp/README.md`, sections Lyrics and The PC's
music: the MSX link.

**v1.5** (engine 0.17; tried on a PicoVerse 2350 as the cartridge ROM): pictures and covers.
**I** opens a picture browser for the JPEGs on the card (folders and pictures only): Enter shows
one full screen in SCREEN 8 (256 colours, dithered, any size of baseline JPEG, the music plays
on), Space marks pictures and **G** plays the marked ones (or the folder) as a slideshow, in
order or shuffled. The same slideshow is a screensaver after 1 to 30 minutes without a key. The
cover view (**V**) shows the track's cover: the picture in the MP3 or its folder, a station's
logo and the song that plays on it, or an album's cover found online (Radio Browser, iTunes,
through the wsrv.nl image proxy, kept on the card), else one of three default pictures; the
small cover now has its own colours for each row of cells. **Z** then COVER shows it big in
SCREEN 8. The pictures, the screensaver and the big cover are `PICOAMP.ROM` only. See
`picoamp/README.md`, sections Pictures and Cover.

| Picture browser | a picture | another | and another.. |
|---|---|---|---|
| ![Pics](picoamp/images/picoamp_pictures.png) | <img width="1866" height="844" alt="5" src="https://github.com/user-attachments/assets/264eb145-3fd3-4715-98a7-6201640eb7e0" /> | <img width="1896" height="695" alt="7" src="https://github.com/user-attachments/assets/65a4c8ad-52d9-44ee-93d4-f49f1f4dbc38" /> | <img width="1862" height="861" alt="3" src="https://github.com/user-attachments/assets/5d97e121-52aa-400e-8871-0f1bfac8cd36" /> |

**v1.4** (engine 0.13; the colours, the member lists, the chart and its headlines tried on a PicoVerse 2350, the
chart's scales and ranges, the order by percent and the tape so far in the host test and the Z80 harness only): **$** opens a market monitor in 80 columns, after the idea of the
[IEX Markt Monitor](https://monitor.iex.nl/). A list of up to 40 instruments in two columns: name,
price, change and percent, the risers green and the fallers red (SCREEN 6 with 80 columns of text); Enter shows the day's course of the chosen one as a
line chart with a price and a time scale over 1D, 5D, 1M, 6M, YTD, 1Y, 5Y or all years, and its latest headlines
under it (T reads them in the news reader); I on an index shows its members (15 indices, lists of up to 100 with
pages), O orders a list by percent, and the region's market headlines pass as a tape over the table. Three regions (1 Europe, 2 Americas, 3 Asia-Pacific), each with its indices, its
currencies, commodities and rates, and the shares of two markets (AEX and DAX; Dow Jones 30 and US
technology; Japan and Hong Kong), and My list from `PICOAMP.INI`. The engine fetches the prices
from Yahoo Finance's chart service (unofficial, no key, delayed by 15 to 20 minutes for most
exchanges) every minute while the page shows, every 5 minutes while an https station plays. See
`picoamp/README.md`, section Markets.

**v1.2** (tested on a PicoVerse 2350 with an NMS 8245, as COM and ROM): engine 0.12 and three new things to
look at while the radio plays. **W**: the weather for the clock's place, with a big picture
that moves (turning sun rays, drifting clouds, stars, falling rain and snow, thunder) and the
next six days. **T**: a news reader in 80 columns (the MSX2's text mode): the headlines of a feed with the
chosen one's summary, the stories scrolled, the full article fetched from the site while you
read, and My feeds beside a catalogue of 111 feeds in 11 topics (world, Europe, Nederland,
Deutsch/Francais/Espanol, US, business, technology, science, sports, games, MSX and retro), to
add and remove from the page itself. On the clock page, **O** sets a sleep timer (the music fades out and stops) and
**A** a radio alarm (the station that plays now, at a time, daily or Monday to Friday, fading
in). The zone line on the clock is gone. On the clock and weather pages row 0 shows the title,
the artist and the station, moving like a ticker; M on the clock picks music colours or one
colour (cyan, green, amber, red, purple, white). The ROM is 64 KB now (four banks). See
`picoamp/README.md`, sections Clock, Weather and News.

**v1.1:** the clock page (tested on a PicoVerse 2350 with an NMS 8245, as COM and ROM).
The engine (0.11) takes the time from the internet over the same WiFi link
as the radio, the place from the internet connection or by name, and the
zone (with summer time) and the weather now from Open-Meteo; the MSX2's own
clock chip is the other choice. Digital 7-segment digits or an analog dial,
colours that turn with the music, a small spectrum. The choices are kept in
`PICOAMP.INI` on the card. See `picoamp/README.md`, section Clock.

PicoAmp v1.0 is also published as third-party firmware in the PicoVerse repository:
[`firmware/third-party/2350/picoamp_by_Jzzy_v1.0.uf2`](https://github.com/cristianoag/msx-picoverse-public/tree/main/firmware/third-party/2350)
(v1.0; `bin/picoamp_wifi.uf2` here is v1.8).

## Spotify, other players and Sonos

PicoAmp on the MSX can be the screen and remote of music that plays somewhere else:

* **Sonos, on its own** (v1.7): Internet radio/Sonos lists the rooms of the house. Enter on one
  shows its song, time, cover and lyrics, and SPACE, N, P, seeking, shuffle, repeat, the volume
  and mute go to the room. No PC, no account: the engine talks to the speakers over the ESP-01.
  The sound stays on the speakers. See `picoamp/README.md`, section Sonos.
* **Spotify and other players of a PC, through [PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp)**
  (v1.6): the PC follows Spotify, the Media Player, VLC, the TIDAL and SoundCloud apps or a browser
  (or a Sonos room, too), and its MSX link (**K**) gives the MSX the song, the cover, the bars, the
  lyrics and the keys (`http://<the PC>:8765/screen`), or the PC's sound itself as a station
  (`/stream.mp3`). See `picoamp/README.md`, section The PC's music: the MSX link.

## Downloads (`bin/`)

| File | What |
|------|------|
| `picoamp-picotube_wifi.uf2` | **PicoAmp and PicoTube** in one firmware (v1.16, PicoTube 1.14), with the ESP-01 WiFi: Y in PicoAmp goes to PicoTube, A in PicoTube back |
| `picoamp-picotube.uf2` | the same without WiFi |
| `picoamp_wifi.uf2` | **PicoAmp**: flash it and the MSX2 boots into PICOAMP. With the ESP-01 WiFi (internet radio) |
| `picoamp.uf2` | the same without the ESP-01 (with a USB cable to PicoAmp for Windows: the PC's network) |
| `picoplay_wifi.uf2` | **PicoPlay** firmware: Nextor (Sunrise IDE on the microSD), the 1 MB mapper, the engine and the WiFi, for SymbOS / MSX-DOS with `PICOPLAY.EXE`, `PICOAMP.COM`, `PVTEST.COM` |
| `picoplay.uf2` | the same without WiFi |
| `PICOAMP.COM`, `PICOAMP.ROM` | the MSX2 player for MSX-DOS, and as a cartridge ROM (64 KB: four banks, the program and its clock, weather, news, markets, lyrics and pictures pages) |
| `PICOPLAY.EXE` | the SymbOS player |
| `PVTEST.COM` | the MSX-DOS test tool |
| `RADIO.M3U` | a few internet radio stations to start with |
| `loadrom.exe` | Cristiano's LoadROM tool (Windows) with the two extra modes: `-pa` PicoAmp, `-p1` PicoPlay (add `-w` for WiFi). It builds the v1.5 firmware; the `.uf2` files here are v1.6 (see Building to make the tool yourself) |
| `SHA256SUMS` | checksums |

The PicoVerse needs a **primary slot** of its own (a cartridge slot of the MSX, not a slot of a
slot expander): these firmwares make the cartridge an expanded slot itself (PicoAmp: the ROM in
sub-slot 0, the engine in sub-slot 3; PicoPlay: Nextor, the mapper and the engine), with its
own sub-slot register at FFFFh, and an expander's sub-slot cannot be expanded once more.

Flash a `.uf2` as any PicoVerse firmware: hold BOOTSEL, plug in USB, and copy the file to the
RP2350 drive. Put your music anywhere on the card's first (FAT16) partition. For internet radio
the ESP-01 must already know your access point (as for the Nextor WiFi tools).

## Documentation

* [`docs/picoplay.md`](docs/picoplay.md): the engine, PicoPlay, PVTEST, internet radio and the
  station directory, the register window for developers.
* [`picoamp/README.md`](picoamp/README.md): PICOAMP's screens, keys, mouse, favourites, search,
  full-screen pictures, and how it is built and tested.
* [`docs/picoamp-explorer.md`](docs/picoamp-explorer.md): putting PicoAmp into the PicoVerse
  Explorer firmware (slot layout, bus rules, engine entry points, memory).

| Spectrum | PicoPlay in SymbOS |
|---|---|
| ![Full screen](picoamp/images/picoamp_fullscreen.png) | [![7](https://msx.pics/images/2026/10/27/7.md.jpeg)](https://msx.pics/image/x56Ke) |

## What is in this repository

| Folder | What |
|--------|------|
| `engine/` | the PicoVerse Audio Engine (`pva_*.c`), with its PC test (`tests/`: a simulated ESP-01, radio servers, the Radio Browser API, ip-api.com, Open-Meteo and news feeds and the full articles, Yahoo Finance, iTunes, the wsrv.nl image proxy and Sonos speakers, 539 checks) |
| `picoamp/` | PICOAMP (Z80, sjasmplus) and its clock, weather and news pages (`clock.asm`, `weather.asm`, `news.asm`, page modules), its Z80 test harness, screen tools and mock-ups |
| `picoplay/` | PicoPlay (SymbOS C Compiler) and PVTEST (sjasmplus), their PC tests, and an openMSX device that runs the engine (`emu/`) |
| `devrig/` | a headless openMSX test bench (NMS 8245 + the cartridge's slot layout). The system ROMs it needs are not included |
| `firmware/` | our changes to Cristiano's LoadROM firmware and tool, as a patch: the bus loop with the engine, ROM types 22 (PicoPlay) and 23 (PicoAmp), the tool's `-p1` / `-pa` options. It also carries the SE-ONE emulation, which shares those files |
| `bin/` | the binaries above |
| `assemble.sh` | puts it all together with the PicoVerse repository, for building |

Only our own work is here. The rest of the firmware (the LoadROM bus code, Nextor, the
mapper, the WiFi bridge, the PC tool) is Cristiano's and lives in
[msx-picoverse-public](https://github.com/cristianoag/msx-picoverse-public).

## Building

PICOAMP and PicoPlay build on their own:

```sh
sh picoamp/build.sh                                   # PICOAMP.COM, PICOAMP.ROM (needs sjasmplus, python3)
make -C picoplay SCC=<scc>/bin SJASMPLUS=sjasmplus    # PICOPLAY.EXE, PVTEST.COM
```

The firmware, the LoadROM tool and the tests need the PicoVerse tree. `assemble.sh` fetches
Cristiano's repository at the tested commit, applies `firmware/*.patch` and copies this
repository's folders into their places:

```sh
./assemble.sh                     # -> ./upstream (not in git)
cd upstream/2350/software/loadrom.pio/pico/loadrom
ln -s <no-OS-FatFS-SD-SDIO-SPI-RPi-Pico> <picomp3lib> lib/   # as for LoadROM itself
cmake -S . -B build -G Ninja -DPICO_SDK_PATH=<pico-sdk 2.2.0> -DPICO_EXTRAS_PATH=<pico-extras> \
      -DPICO_BOARD=pimoroni_pga2350 -DCMAKE_BUILD_TYPE=Release
ninja -C build                    # -> dist/loadrom.bin
cd ../../tool && make             # embeds it: loadrom.exe (on Linux: gcc src/loadrom.c)
loadrom -pa -w -o picoamp_wifi.uf2
```

* The v1.7 `.uf2` files were made with the Pico SDK 2.3.1 and GCC 15.2 (xPack), as the
  firmware's README says; the v1.9 ones with the SDK 2.3.1 and GCC 14.2.1 (4 KB of heap);
  `firmware/check-heap.sh build` wants 3 KB of heap at least.
* Diagnostics: `sjasmplus -DROMBUILD -DDIAG` builds a PICOAMP.ROM whose top line shows the
  engine's heartbeat, its last command and state, timeouts, stray interrupts, the main loop's
  pace and the stack (`picoamp/diag.asm` explains it), and on an engine fault its note, page
  by page. Built with `PVA_PANIC_TRACE` defined (in `pvaudio/pva_hal_pico.c` of the tree; the
  SDK's own flags must stay), the engine's panic note also holds the heap in use and the code
  addresses on its stack: look them up with `arm-none-eabi-addr2line -e build/loadrom.elf`.
  The v1.15 `.uf2` files: the SDK 2.3.1 and Arm GNU Toolchain 14.2.rel1.
* USB cable test: `make -C .../pvaudio/tests usb_e2e` (see its Makefile): the engine's link
  over a pty to PicoAmp for Windows' test build. `game_e2e` does the same for the game link
  (with PicoAmp for Windows' stand-in for openMSX, `tests/fake_tools/openmsx`).
  The v1.16 `.uf2` files: the SDK 2.3.1 and Arm GNU Toolchain 14.2.rel1 (heap: 3956 bytes).
* Libraries: [no-OS-FatFS-SD-SDIO-SPI-RPi-Pico](https://github.com/carlk3/no-OS-FatFS-SD-SDIO-SPI-RPi-Pico)
  and [picomp3lib](https://github.com/ikjordan/picomp3lib) (Helix MP3), the
  [Pico SDK 2.2.0](https://github.com/raspberrypi/pico-sdk) and
  [pico-extras](https://github.com/raspberrypi/pico-extras).
* Engine test: `make -C upstream/.../pvaudio/tests host_pva && ./host_pva <folder with cbr128_v23.mp3>`.
* After working in `upstream/`, `./assemble.sh --back` copies the four folders back here.
* `UPSTREAM_REV=main ./assemble.sh` tries the newest PicoVerse instead of the tested commit.

## Credits and licence

By **JZZY & Claude**, 2026, on the MSX PicoVerse by **Cristiano Goncalves (The Retro Hacker)**.
The engine uses the Helix MP3 decoder (picomp3lib), the Helix AAC decoder (RealNetworks,
RPSL; `engine/helixaac`) and FatFs. Weather and
places: [Open-Meteo](https://open-meteo.com/) (CC BY 4.0); the place of the
internet connection: [ip-api.com](https://ip-api.com/). Both are free for
non-commercial use. The news comes from the feeds' own publishers; PICOAMP
only shows their headlines and summaries.

Licensed as the PicoVerse project: [Creative Commons Attribution-NonCommercial-ShareAlike 4.0](LICENSE.txt).
