# PICOAMP – MSX-DOS player for the PicoVerse Audio Engine

PICOAMP is a full-screen MP3/WAV and internet radio player for MSX-DOS. It
looks like a mix of Winamp and the MUBScope player. It needs an **MSX2** and a
PicoVerse 2350 cartridge running the PicoPlay firmware (Audio Engine 0.8 or
newer; 0.9 for the station search, 0.11 for the clock's internet time, 0.12
for the weather, the news, the sleep timer and the alarm). The engine does
the decoding, the equalizer and the sound analysis.
PICOAMP only copies the data and draws it.

![PICOAMP playing](images/picoamp_playing.png)

| Oscilloscope (V) | Equalizer (G) |
|---|---|
| ![Scope](images/picoamp_scope.png) | ![Equalizer](images/picoamp_equalizer.png) |

| Full screen (Z): bars, mirror, plasma | Help (?) |
|---|---|
| ![Full screen](images/picoamp_fullscreen.png) | ![Help](images/picoamp_help.png) |

| Clock (C): digital | Clock: analog |
|---|---|
| ![Digital clock](images/picoamp_clock_digital.png) | ![Analog clock](images/picoamp_clock_analog.png) |

| Weather (W) | News (T) |
|---|---|
| ![Weather](images/picoamp_weather.png) | ![News](images/picoamp_news_list.png) |

## Running it

Two builds of the same program:

* `PICOAMP.COM` for MSX-DOS 2 / Nextor, with the PicoPlay firmware
  (`loadrom -p1 -w`).
* `PICOAMP.ROM`, a 64 KB cartridge ROM (four 16 KB banks), with the PicoAmp firmware
  (`loadrom -pa -w`): the MSX boots straight into the player, without Nextor.
  It copies itself to RAM at 8000h and reads the keys through the BIOS; Q
  goes back to the BIOS (and on to BASIC). F and D change the favourites
  through the engine (below). See `docs/picoamp-explorer.md` for putting it in
  the Explorer.


```
PICOAMP            start in the root folder of the card
PICOAMP /MUSIC     start in a folder
```

The engine is found by itself in any slot, as PVTEST and PicoPlay do.

## Screen

| Area | What it shows |
|------|---------------|
| Title bar | State (PLAYING / PAUSED / STOPPED), position in the playlist, a **?** box (the help page) and a close box for the mouse |
| Big digits | Elapsed time |
| State | STOPPED, PAUSED, PLAYING 1/38; for a station its name about 3 s, then PLAYING 1/38 about 1 s |
| Info lines | Title, artist (the station for radio), then bit rate, sample rate and mono/stereo, and for a station HTTP or HTTPS ("128K 44.1KHZ ST HTTPS"; or "BUFFERING 40%"). The volume bar turns red while muted (M) |
| Seek bar | Position in the track; for radio, how full the buffer is |
| Picture | Spectrum: 24 bars from 60 Hz to 16 kHz on a log scale, 2 dB a step, with falling peak dots. Or the oscilloscope, the cover (with 12 bars beside it), or the equalizer |
| Level | VU meters, left and right |
| List | The folder or radio list, with the path, the number of entries and page arrows |
| Bottom row | Control icons, SHF / REP (green when on), EQ, volume |

Titles, artists, the format line, the path and the list are in 6-pixel text
(42 characters a screen row; the MSX font is drawn for 6-pixel cells). On an MSX with the
international character set (a European one) the accented letters show as the MSX has them
(é ü ñ å ç Ä Ö É Ñ Ã Õ ...; engine 0.20 and later); letters the MSX has no glyph for (ő ł č ...)
show plain, as on a Japanese MSX all of them do. A title,
artist, station or file name that is longer than its place still stands
still for a second and then scrolls like a news ticker, round and round. One
text moves at a time (the title first, then the artist, then the chosen list
entry), so the rest of the screen stays smooth. Moving through the list gives
the turn to the entry you are on.

The internet radio folders (countries, genres, decades, favourites) work as in
PicoPlay. A station shows `http` or `https` at the right of its line (an http
station leaves the ESP-01's one secure connection to the news). While the engine fetches a list from the Radio Browser directory,
PICOAMP shows "LOADING THE LIST...".

## Keys

| Key | Action |
|-----|--------|
| Up / Down | Select |
| Left / Right | Page up / down |
| Enter | Open a folder, play a file or a station |
| BS | Parent folder |
| Space | Pause / play |
| S | Stop |
| N / P | Next / previous track |
| + or = / - | Volume |
| M | Mute on/off (the volume stays; its bar turns red) |
| , / . | 10 seconds back / forward (files that can seek) |
| H | Shuffle on/off |
| R | Repeat on/off |
| V | Spectrum / oscilloscope / cover (engine 0.14; logos, song covers online, default pictures: 0.16) |
| G | Equalizer screen |
| E | Next equalizer preset (Flat, Rock, Pop, Jazz, Classic, Voice, Bass, Loud) |
| Z | Full screen pictures: bars, mirrored bars, plasma, the cover (twice as big) |
| C | The clock page |
| W | The weather page |
| T | The news page |
| $ | The market monitor |
| L | The lyrics page (the PC's screen mode, engine 0.18) |
| I | The pictures page and slideshow (`PICOAMP.ROM`, engine 0.17) |
| K | The game link (`PICOAMP.ROM`, engine 0.26, the USB cable): a game runs on the PC in PicoAmp for Windows (the blueMSX core), this MSX is its keyboard and joysticks (see Game link) |
| Y | PicoTube, with the firmware that holds both (`PICOAMP-PICOTUBE.UF2`, `PICOAMP.ROM`, engine 0.23): the music stops, the cartridge starts again as PicoTube and the MSX resets after about 2 seconds. PicoTube's A comes back; switching the MSX off and on starts PicoAmp again |
| F | Add the chosen station (or the one that plays) to the favourites |
| D or DEL | Remove the chosen station from the favourites (in Internet radio/Favourites) |
| / or J | Search the station directory by name |
| ? | The help page with all the keys (any key closes it); the credits at its bottom change colour on the beat of the music |
| ESC / Q | Quit to MSX-DOS (the music keeps playing). The ROM: Q only (to BASIC); ESC only closes pages there |

### Favourites

The favourites are `RADIOFAV.M3U` in the root of the card, the same file
PicoPlay writes; the engine reads it for Internet radio/Favourites.
`PICOAMP.COM` writes it through MSX-DOS 2 (Nextor), on the drive it was
started from (the `PROGRAM` environment item), else A:. `PICOAMP.ROM` has no
MSX-DOS: it asks the engine to add or remove the station (FAV_ADD / FAV_DEL,
engine 0.10), which the PicoAmp firmware allows because nobody else writes
the card there. A message in the path line says what
happened ("Added to the favourites", "Already a favourite", ...).

### Lyrics

**L** (ROM, engine 0.18) opens the lyrics page for what plays: a file on the card, an internet
radio station's song (when the station names it), or the PC's song through the MSX link. The
engine asks [LRCLIB](https://lrclib.net) (a free, open lyrics database; no account) over the
WiFi: a file by its artist, title, album and length, a station's song by its artist and title.
Synced lyrics follow the song: the line sung now is yellow on a light band, the ones sung grey,
the ones to come white below; plain lyrics (no timing) scroll through a file. Up/Down move a
row, Left/Right ten rows, 0 follows the song again, L (or ESC) goes back to the player.

A station's song that begins while it plays is timed from when its title came. When you tune
in during a song, nobody knows how far it is: the header says ENTER: SYNC and no line is lit.
Move the line that is sung now into the middle (it shows on a band) and press **Enter**: the
words follow from there. Enter does the same any time the timing is off, and `[` / `]` move
it 0.5 s back or on. **R** looks for the words again (also done by itself 20 s after LRCLIB
did not answer). The words are looked for when the page is open and the song changes; they
are kept in the stream's memory (no card writes). With the PC's screen (`/screen`) the PC sends them instead.

### The PC's music: the MSX link

[PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp) links the MSX to what the
PC plays: Spotify, the Media Player or another player it follows, or its own files and
stations. On the PC, **K** turns its MSX link on and shows its address, e.g.
`http://192.168.1.20:8765/` (Windows may ask once whether PicoAmp may take connections on
the network: allow it for private networks). There are two ways to use it; add either or
both to `RADIOFAV.M3U` on the card and play them from Internet radio/Favourites:

```
#EXTINF:-1,PicoAmp on the PC: screen and remote
http://192.168.1.20:8765/screen
#EXTINF:-1,PicoAmp on the PC: the sound
http://192.168.1.20:8765/stream.mp3
```

(the PC also gives these lines at `http://<the PC>:8765/picoamp.m3u`). Both need engine 0.18
(this repository's v1.6 firmware); the station's reply says `X-PicoAmp`, so the engine
knows it is the PC.

**`/screen`: the MSX as the PC's screen and remote.** The sound stays on the PC; the MSX
shows what it plays, in step with it: the song, its time and the seek bar, playing or
paused, the cover (when the PC has made it), the PC's format line (`SPOTIFY 48.0KHZ`) and
the bars, as the PC's own bars move (25 times a second). **L** opens the lyrics page (see Lyrics) with the
words of the PC's song, which PicoAmp for Windows finds on LRCLIB and sends along. Synced lyrics follow the song: the line sung now is yellow on a light
band, the ones sung grey, the ones to come white below; plain lyrics (no timing) scroll
through the song. Up/Down move a row, Left/Right ten rows, 0 follows the song again, L (or
ESC) goes back to the player.

**`/stream.mp3`: the PC's sound on the MSX.** An internet radio station of the PC: the
sound (MP3, 160 kbit/s) plays on the MSX, the bars move on it, and the song shows as a
station's song does. The MSX plays a few seconds behind the PC (its stream buffer), so
turn the PC's own speakers down.

In both:

* SPACE, N and P go to the PC (and through it to its player): pause and play, the next
  and the previous song. `,` and `.` seek 10 seconds in the PC's song (in the screen
  mode a click on the seek bar too), H and R switch its shuffle and repeat. The stream
  plays on: while the PC pauses, it sends silence.
* A song's cover comes from the PC (the real album art, made there as the MSX wants it:
  80 x 80, baseline JPEG), not from the iTunes search; the full screen cover (Z) too, at
  281 x 192.
* The volume keys and M are the PC's (PicoAmp's own, or the followed player's in
  Windows's mixer), and the screen shows the PC's volume.
* The equalizer and balance are the PC's sound's: they show **EQ REMOTE** and do not
  change while the link plays (yours are kept and come back after it).

### Sonos

**Internet radio/Sonos** (engine 0.19) lists the Sonos rooms in your network, and makes
the MSX the screen and remote of one, as the PC's screen above: no PC and no account
needed, the engine talks to the speakers itself over the ESP-01. The sound stays on the
speakers.

* Opening the folder searches the network (an SSDP search over the ESP-01's UDP, a second
  or two; LOADING THE LIST shows meanwhile). One speaker tells all the rooms. A room is a
  group of speakers, named after the one that leads it (`Kitchen + 1`); a pair, a sub or
  surrounds are one room. Each time the folder is opened the rooms are searched again,
  as groups change.
* Enter on a room plays it as the PC's screen does: its song, artist and album (a station
  on the Sonos: the song it plays and its name), its time and the seek bar, playing or
  paused, `SONOS <ROOM>` as the format line, and its volume. The bars move on a pretend
  sound while it plays (its own sound does not come to the MSX).
* The keys go to the room: SPACE play and pause (a station on the Sonos cannot pause: it
  stops), N and P its next and previous song, `,` `.` and the seek bar seek, H and R its
  shuffle and repeat, the volume keys and M the room's volume and mute (the whole
  group's). The equalizer shows **EQ REMOTE**.
* The cover is the song's, from the iTunes search (as a station's song); **L** shows its
  words from LRCLIB, timed by the room.
* A room that joins another group is followed to that group.
* **F** adds a room to Favourites, as a station (`sonos://...` in `RADIOFAV.M3U`).
* When the search finds nothing (a network that keeps the search from the speakers, or an
  ESP-01 firmware without UDP), name a speaker in `PICOAMP.INI`, any one of the house:

```
[sonos]
ip=192.168.1.30
```

### Network

**Network** (engine 0.21), the second folder of the root after Internet radio, plays the
music on other computers in the house, as folders: browse them as the card's, Enter on a
song plays that folder's songs. MP3 and WAV, streamed over the ESP-01, with their length,
the seek bar and `,` `.` seeking, as files from the card.

* Opening it looks for the sources (a second or two; LOADING THE LIST shows meanwhile):
  * **PicoAmp on the PC**: the music folder of [PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp)
    (its list's Music folder, the same as the TV app's), when its MSX link is on (K on the PC).
    The engine knows the PC from `[network] pc=` in `PICOAMP.INI`, else from the MSX link
    that plays, else from a favourite on the link's port (the `http://<the PC>:8765/screen`
    or `/stream.mp3` line of the MSX link, see above):

    ```
    [network]
    pc=192.168.1.20
    ```

  * **Media servers** (UPnP / DLNA) in the network: a NAS, Windows Media Player's media
    sharing, Plex, Jellyfin, MiniDLNA, Serviio, Twonky ..., by their own names (an SSDP
    search over the ESP-01's UDP, as for Sonos). A server's folders are its own (Music,
    Artists, Albums, Folders ...), 100 entries at a time: **More...** at the end of the list
    asks for the next 100.
* The PC's folders come first, then its MP3 and WAV files by name (other files are left
  out); a server's come in its order (its FLAC, AAC and other songs that the engine does not
  play are left out; of a song in several forms, its MP3).
* A song starts after a second (its buffer fills); its tags (ID3) come from its first bytes,
  the server's names before them; the cover is the song's from the iTunes search (as a
  station's song). At the end of a song the next one of the folder plays; shuffle and
  repeat work as on the card. A seek fetches the song again from that place.
* BS (or `..`) goes up: at a source's top to the sources, from there to the card's root.
  Opening Network again searches the sources again.
* WAV: as much as the ESP-01's link carries (about 80 KB/s): 22 kHz stereo or 44 kHz mono
  16-bit; a CD-quality WAV (176 KB/s) stutters. MP3 at any bit rate.
* Nothing found: an ESP-01 firmware without UDP finds no media servers (the PC, given in
  `PICOAMP.INI`, still shows); some routers keep the search from the servers too.

### The USB cable

**The USB cable** (engine 0.22): with a USB cable from the PicoVerse's USB port to the PC,
[PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp) can be PicoAmp's network
instead of the ESP-01: everything the engine fetches (internet radio, the station
directory, covers, lyrics, the clock's time, weather, news, markets, Sonos, Network, the MSX
link) goes over the cable and the PC's own network, its https included, about six times as
fast as the ESP-01's link.

* Only in the PicoAmp firmware (`picoamp*.uf2`, ROM type 23): there the USB port is not used
  for USB storage, so it can be a serial port to the PC. PicoPlay (Nextor) is unchanged.
* PicoAmp for Windows (with the USB cable on in its settings, as for PicoTube) finds the
  port by itself and answers; from the next quiet moment on the engine's requests go over
  the cable. Pull the cable or close PicoAmp for Windows, and the ESP-01 again (a request on
  its way then fails once, as a dropped WiFi would).
* Without an ESP-01 (`picoamp.uf2`) the cable alone gives PicoAmp its network.
* https: the ESP-01 would encrypt it; over the cable the PC makes the request with its own
  HTTPS client (WinHTTP: the system's certificates) and gives the reply back.
* How it works: `engine/pva_usb.c` (the hello "PICOAMP USB 1", the answer "VESP 1", the
  switch between two requests), `engine/pva_usb_pico.c` (TinyUSB's CDC device, Raspberry Pi's
  VID 2E8A, PID 000A); the same UNAPI ESP8266 requests as over the UART.

### Game link

**The game link** (v1.17, engine 0.26, `PICOAMP.ROM`): **K** opens PicoLink's menu on this MSX,
its own: the labels, the cursor and the scrolling are in the page, so going through it is instant
and sends nothing. [PicoAmp for Windows](https://github.com/Jzzy-dev/win-picoamp) gives only what
is its: the values (the game and cartridge 2, the emulator, the machine, the RAM mapper, the sound
cartridges, the drives, the video options, the mouse ...), a value changed (Left/Right, or Enter),
the lists to choose from, and Start.

* **Up/Down** choose, **Left/Right** change a value, **Enter** on Start / Back to the game / Reset
  the MSX, or on the game, cartridge 2, the machine, the hard disk or floppy A: its list (the PC's
  folders and drives; Up/Down, Left/Right 16 at a time, Enter goes into a folder or chooses, ESC back).
* **ESC**: back to PicoAmp, at any time in the menu (a game that runs goes on, with the PC's keys).
* The MSX's menu and the menu in PicoAmp for Windows' window go together: the window's bar follows
  this cursor (each move is told, nothing waited for), and a few times a second, when no key was
  pressed for a moment, the page asks for the values: what was changed in the window shows here
  (only the rows changed), its bar's moves too, and a game started there makes this MSX its keyboard.
* **Start** plays the game on the PC (its picture and sound there, full screen on the TV if wanted);
  this MSX is then its keyboard and joysticks: the 11 rows of the key matrix and both joysticks,
  whenever they change, read each interrupt in a loop of its own while the game plays (as PicoLink:
  a press or a key let go reaches the PC in a few milliseconds; every half second again). The
  key click is off while it plays.
* **Hold SELECT and STOP** for a second while it plays: the menu again (the game waits).
* It needs the USB cable (the ESP-01 does not know the request); without it the page says so (ESC,
  BS or K back).
* How it works: `PVA_C_GAME`'s requests 8 KMENU (the MSX's ID bytes, act: 0 the values (the console
  opens on the PC; a game waits), 1 a value changed, 2 Enter on Start / Reset, 3 back to PicoAmp, 4
  the cursor's item, 5 only the values; answer: the act, flags (bit 0 a game runs, bit 1 the menu is
  open), the window's bar, a count of the window's own keys, the items shown with their numbers and
  values, the labels are the MSX's) and 9 KFILES (act 0 a list at the one chosen, 1 its entries from an index, 2 one chosen:
  a folder's list, else done; answer: the count, the one chosen, the first, the folder, at most 16
  entries). The page asks and waits for its answer (a few frames over the cable); only moving the cursor past a list's 16 asks for the next 16.
* The harness: `test/game_fake.c` answers both with a small menu and a list of 20 games.

### The game link console (PicoLink)

The link firmware, which boots the MSX straight into the game link with its menu on the PC (Asgard
style), is its own project: [msx-pico-link](https://github.com/Jzzy-dev/msx-pico-link) (`link.asm`,
LINK.ROM, `picolink.uf2`). It uses this engine (0.26: `PVA_C_GAME`, its requests 1 input, 6 the
console's hello) and this firmware, LINK.ROM in PICOAMP.ROM's place. The harness here runs it
(`test/game_fake.c`; `PICOAMP_MSXMOUSE="t:dx,dy;..."` gives it a mouse in port A).

### Clock

C opens a page with the time, digital or analog, for having the MSX on with
the radio playing:

* **Digital:** HH:MM in 7-segment digits 80 pixels high, a blinking colon, a
  seconds bar, the date, the place, and one line with the weather now
  (-0.4 C Rain) and where the time comes from. Below it the sleep timer and
  the alarm, when they are set.
* **Analog:** a dial with hour strokes and minute dots, the hour and minute
  hands, a second hand of red dots (sprites), the time in big digits beside
  it, the day, the date, the place, the weather, the sleep timer and the
  alarm.
* **Colours:** the digits, the dial and the small spectrum are four colours
  that turn round a colour wheel while music plays, faster when it is louder,
  brighter with the bass; or one colour of your choice (X: music, cyan,
  green, amber, red, purple, white, kept in `PICOAMP.INI`).
* **The small spectrum:** 24 bars of 4 cells at the bottom (B: on/off).
* **Row 0:** what plays: the title, the artist and, for a radio station, its
  name ("Song - Artist  | Station"), moving like a ticker when it is longer
  than the row. The weather and news pages and the full screen pictures (Z) have
  the same row 0.

| Key | Action |
|-----|--------|
| Left / Right, V, a click | Digital / analog |
| I | The time: internet / the MSX's clock chip |
| L | The place: type a name and Enter (a list to choose from), or Enter alone for the place of the internet connection |
| X | The colours: music, then cyan, green, amber, red, purple, white |
| B | The small spectrum on / off |
| K | Set the MSX's clock chip to the internet time |
| O | The sleep timer: 15, 30, 45, 60, 90 minutes, off |
| A | The alarm: type the time (7:30, 0730; a `w` after it: Monday to Friday only), Enter; Enter alone switches it off |
| W, T | The weather page, the news page |
| C, Z, ESC, Enter, BS, the right button | Back |

The other playback keys keep working.

**Where the time and the place come from.** The engine (0.11) keeps the
time: every web reply over the ESP-01 carries the time (its Date header), and
the RP2350 counts on from it. The place is either the one of the internet
connection (ip-api.com) or one found by name (Open-Meteo's geocoding); the
zone with summer time and the weather now come from Open-Meteo's forecast,
asked again every 30 minutes. All of this goes over the same WiFi link as the
radio, while it plays, and PICOAMP gets it ready as local date and time: no
date sums on the Z80. Without WiFi, or with an older engine, the page shows
the MSX's own clock chip (MSX2), and says so. Open-Meteo and ip-api.com are
free for non-commercial use and need no key.

![Choosing a place](images/picoamp_clock_place.png)

**Sleep timer and alarm** (engine 0.12). The engine does both, so they work
after PICOAMP has quit too. In the sleep time's last 30 seconds the music
fades out, then it stops. The alarm plays what played when it was set (a
station or a file; "Play the station for the alarm first" when nothing
plays) at its time, every day or Monday to Friday, fading in over a minute;
"Alarm 07:30 !" shows while it rings, until a playback key is pressed. The alarm
is kept in `PICOAMP.INI` (below), so it still rings after the cartridge was
switched off and on, if PICOAMP or the PicoAmp ROM has been started and the
WiFi has the time.

![Sleep timer and alarm](images/picoamp_clock_alarm.png)

### Weather

W opens the weather for the clock's place (engine 0.12, WiFi):

* **Now:** a big picture that moves (the sun's rays turn, clouds drift,
  stars twinkle at night, rain and snow fall as sprites, a thunderstorm
  flashes), the temperature in big digits, the weather in words, how warm it
  feels, the humidity and the wind, the date and the time.
* **The next days:** up to six columns: the day, a small picture, the
  highest and lowest temperature and the chance of rain.

The data is Open-Meteo's forecast, which the engine asks for again every 30
minutes. C goes to the clock, T to the news, W, ESC, Enter, BS or the right
button back to the player.

### News

T opens a news reader (engine 0.12, WiFi) in the MSX2's 80-column text mode,
26 rows, one line a headline, as an RSS reader. It opens in My feeds; ESC
there goes to the headlines read last, or back to the player. Row 0 has what plays and the
time; a bar under it says what you see.

* **The headlines** of a feed, newest first, with their time ("20:15" today,
  else "29 Oct"), 17 at a time; the chosen one's summary is under the list.
  Stories without a date follow the dated ones in the feed's order. S switches
  to the feed's own order (for example BBC News' editorial order) and back.
  When there is no more room, the oldest story makes room for a newer one, so
  a long feed with the oldest first still shows its newest.
  Up/Down choose, Left/Right turn a page, Enter reads the story, 1-9 open the
  first nine feeds of My feeds, F (or BS) My feeds.
* **A story:** its title, the feed and the date in the bar, and its text,
  scrolled with Up/Down (a line) and Left/Right (a page); the bar under it
  says what it is and which lines show. Enter fetches the **full article**:
  the engine takes the whole text from the feed when the feed has it, else
  from the story's web page (only its paragraphs: menus, scripts, captions,
  headers and footers are left out). It shows while it comes in ("Fetching
  the full article... 34 KB (45%)", the share when the site says the page's
  size), so a long page can be read from its start;
  Enter again goes back to the summary. Sites that build their pages with
  JavaScript or keep them for subscribers give no text: then the summary
  stays ("No full article from the site"). N/P: the next or previous story,
  ESC or BS: the headlines (an article still coming in stops there; what came
  in stays, and Enter on it later fetches the rest).
* **My feeds** (F): your favourite feeds on the left, the catalogue on the
  right: 11 topics (World news, UK and Europe, Nederland, Deutsch/Francais/
  Espanol, US news, Business, Technology, Science and space, Sports, Games,
  MSX and retro computing) with about 111 feeds, gathered from the lists of
  opentweet.io, feeder.co, rssly.io and feedspot. Left/Right (or Tab) change
  the side; on the right Enter opens a topic and adds the chosen feed (a `*`
  marks the ones in My feeds), BS goes back to the topics; on the left Enter
  reads the feed, D or DEL removes it, U/J move it up or down. Up to 20 feeds.

**Secure feeds and a secure station.** The ESP-01 keeps one TLS (https)
connection at a time. When a radio station plays over https and a feed or an
article is https too (most are, and the BBC's http feeds move to https), the
station lends its connection: it closes it while its buffer plays on, the
engine reads the feed, and the station connects again, usually without a
gap. It lends it only with its buffer full (or after 4 s), and it connects
again straight to the address it ended at (after the station's redirects,
with the address known), so it is back sooner: a station behind two
redirects (StreamTheWorld) took 2-4 s, now about 1. The music still jumps
by the seconds it was away. A big feed comes in pieces too, as an article
does (below). An http version of a station needs no lending at all: the
format line shows HTTP or HTTPS. A long article page would take longer than the buffer lasts, so it comes
in pieces: a piece ends while the radio's buffer still holds enough for the
station to connect again (its last TLS open time plus 1.5 s, from its bit
rate), the station fills its buffer again ("Article, the radio's turn..."),
and the next piece asks the site for the rest (an HTTP Range request from
where the last piece ended), until the article is in or you press ESC. The
text shows as it comes. A site that does not answer Range requests sends the
whole page again; then the article stays a part ("Part of it (Enter: the
rest)"), and Enter reads the rest with the radio waiting (it pauses when its
buffer is empty and goes on after). With an http station there is no
lending; the article's reading then waits while the radio's buffer is below
half (until it is at 3/4 again, at most 8 s at a time).

I shows what the engine says about the news: the feed's state and error, its
memory, and the engine's last log lines (the web requests and their
answers), for finding out why a feed does not come.

C goes to the clock, W to the weather, T (or ESC in the headlines) back to
the player; the other playback keys keep working (N and P are the stories in
a story). The page has no mouse pointer (the text mode has no sprites).

The engine reads a feed (RSS 2.0, RSS 1.0/RDF or Atom) while it comes in and
keeps up to 40 stories with their summaries (HTML and entities taken out, the accents the
MSX has kept, paragraphs kept), and wraps the text into lines for the MSX. In
the PicoPlay firmware (MSX-DOS) the engine has less memory: it then takes
24 KB of the radio's stream buffer for the news (72 KB are left, about 4.5
seconds at 128 kbit/s); an article keeps about 9 KB of text there, 16 KB in
the PicoAmp ROM mode.

| Headlines | A story (the full article) |
|---|---|
| ![News](images/picoamp_news_list.png) | ![News story](images/picoamp_news_story.png) |

![My feeds and the catalogue](images/picoamp_news_feeds.png)

### Markets

$ opens a market monitor (engine 0.13, WiFi) with 80 columns in SCREEN 6
(512 x 212 dots in four colours: navy, white, green and red; the 80-column
text mode has only one colour pair besides its own). A list shows up to 40
instruments in two columns of 20: name, last price, change and percent
against the previous close; a riser's change is green, a faller's red. The
chart's columns are green above the previous close and red under it. The line above has the region, the list and the time of the
last update.

| Key | Action |
|-----|--------|
| Left / Right | The previous / next list of the region |
| Up / Down | Choose an instrument (a list of more than 40 has pages: past the last row is the next page) |
| Enter | The chosen one's course as a line chart, with its latest headlines under it (there: Left/Right the range, Up/Down the next instrument, T the headlines in the news reader, Enter, BS or ESC back) |
| I | On an index: its members in the list's place; BS back to the list |
| O | The order: as the list has them, the risers first, the fallers first (by percent) |
| 1 2 3 | The region: Europe, Americas, Asia-Pacific |
| U | Update now |
| C W T | The clock, weather and news pages |
| $ or ESC | The player |

Each region has four lists: Indices; Currencies, commodities, rates; and the
shares of two markets (Europe: AEX and DAX; Americas: Dow Jones 30 and US
technology; Asia-Pacific: Japan and Hong Kong). The catalogue is in
`engine/pva_markets_cat.c` (every symbol checked against the service on
13 November 2026). Commodities and crypto have their currency in the name
("Gold USD/oz", "TTF EUR/MWh", "Bitcoin EUR").

**Index members.** I on an index shows its members: AEX, AMX (with a few
other midcaps), DAX, CAC 40, FTSE 100, Euro Stoxx 50, BEL 20, IBEX 35, Dow
Jones 30, Nasdaq 100, the S&P 100 for the S&P 500, the larger ones of the
Bovespa, IPC Mexico, Hang Seng and the 40 largest of the Nikkei 225. The
lists are in the firmware (the source has no list of an index's members
without a key), as they were in November 2026: a symbol the source no longer
knows shows no price. A list has up to 100 rows; a hundred prices are five
requests.

**The tape.** Row 1 of the table shows the region's market headlines as a
tape (Yahoo Finance's feed for its main indices, fetched every 15 minutes
while the page shows), a character on every 8 interrupts.

**The chart** is a line of 198 points, green above the previous close (the
dashed line) and red under it, with a price scale at the right (round
prices, dotted) and a time scale under it, in the time of the clock's
place. Left and Right choose the range: 1D (the exchange's day, a point
every 15 minutes), 5D (hours; the days' names), 1M, 6M, YTD and 1Y (days;
weeks or months), 5Y (weeks; years) and All (months; years). For the longer
ranges the change and the dashed line are against the close before the
range. Under it come the
instrument's four latest headlines from Yahoo Finance's feed for its symbol
(often news of its sector); T opens them in the news reader, where Enter
reads a story and fetches its article as for any feed, and ESC or BS comes
back to the markets. Without a setting the region follows the clock's time
zone. My list is a fifth list in every region, when `PICOAMP.INI` has one:

```
[markets]
region=europe
list=ASML.AS,INGA.AS,AAPL,BTC-EUR,EURUSD=X
refresh=60
```

`list` takes up to 40 Yahoo Finance symbols (as in the address of an
instrument's page there), `region` is `europe`, `americas` or `asia` (written
by 1 2 3), `refresh` the seconds between updates (60, at least 20).

The prices come from Yahoo Finance's chart service
(`query1.finance.yahoo.com/v8/finance/spark`, 20 symbols a request). It is
not an official interface: it needs no key, most exchanges are delayed by 15
to 20 minutes, and it may change or stop. The service is https only and the
ESP-01 has one TLS connection, so while an https station plays the station
lends its connection for each update and connects again (it plays from its
buffer meanwhile); the updates then come every 5 minutes. With an http
station or a file nothing is interrupted. The engine fetches only while the
page shows.

### Pictures

I opens a picture browser (`PICOAMP.ROM` with engine 0.17; `PICOAMP.COM` has
no room left for it). It starts in `/PICTURES` and lists only folders and
JPEG files (`.jpg`, `.jpeg`), sorted, folders first. The engine decodes the
picture (TJpgDec, in steps between the audio work, so the music keeps
playing), scales it to fit 256 x 192 with the MSX's dot shape (1.1 : 1) and
black bars where the shape differs, and dithers it (Floyd–Steinberg) to the
256 colours of SCREEN 8 (3 bits green, 3 red, 2 blue). PICOAMP takes the
rows a few at a time and draws them into the hidden VRAM page; the page flips
when the picture is complete. Any size works (a 4000 x 2250 photo takes a
few seconds); progressive JPEGs are refused with a message (most cameras and
phones write baseline ones). The engine borrows the cover's memory while a
picture is decoded, and draws the cover again afterwards.

| The browser | A picture |
|---|---|
| ![Pictures](images/picoamp_pictures.png) | ![A picture](images/picoamp_picture.png) |

| Key | Action |
|-----|--------|
| Up / Down, Left / Right | Choose (Left/Right a page) |
| Enter | Open a folder, or show the chosen picture (there: Left / Right the previous / next one, Space marks it, any other key back) |
| BS | Parent folder |
| Space | Mark / unmark the chosen picture (a `*` and yellow) |
| A | Mark all pictures (or, if all are marked, none) |
| G | Slideshow: the marked pictures, or all of the folder (Right the next one now, any other key back) |
| O | Screensaver: off, 1, 2, 5, 10, 15, 30 minutes |
| R | The slideshow's interval: 5, 10, 20, 30, 60 seconds |
| U | Shuffle on/off |
| F | This folder for the screensaver |
| ESC or I | The player |

The screensaver starts the slideshow of its folder after the chosen minutes
without a key, while the player's own screen shows (not on another page);
any key returns to the player. The settings are in `PICOAMP.INI`:

```
[pictures]
saver=5
interval=10
shuffle=off
folder=/PICTURES
```

### Settings: PICOAMP.INI

`PICOAMP.INI` in the root of the card keeps the clock's settings:

```
[clock]
face=analog
time=internet
colours=music
spectrum=on

[location]
mode=place
name=Zurich, CH
lat=47.36667
lon=8.55

[alarm]
on=on
time=07:30
days=weekdays
play=http://icecast.omroep.nl/radio2-bb-mp3
name=NPO Radio 2

[news]
feeds=bbcw,nos,ars,mrc,#1
feed1=My club|https://www.example.org/news/rss
```

The engine reads the file when PICOAMP starts (and starts the clock with it);
`location.mode=ip` (the default) takes the place of the internet connection.
`[alarm]` is written by A on the clock page; `days` is `daily` or `weekdays`.
`[news] feeds` is My feeds, written by the news page: the catalogue's codes
(in `engine/pva_news_cat.c`) and `#n` for a feed of your own, given as
`feedN=Name|URL` (http or https, n 1-9). Without `feeds` My feeds are BBC
News World, Al Jazeera, DW, The Guardian World and NOS, and your own feeds
after them. `[news] sort` is `date` (newest first, the default) or `feed`
(the feed's order), set with S. `clock.colours` is `music`, `cyan`, `green`, `amber`, `red`,
`purple` or `white`. `[network] pc` is PicoAmp for Windows' address for Network (an IP
address, `host:port` or the link's URL), `[sonos] ip` speakers for the Sonos search.
A changed setting is saved when the page closes (or PICOAMP quits): by the
engine in the ROM version, by PICOAMP through MSX-DOS in the COM version, on
the same drive as the favourites. The file can be edited by hand; comments
(`;`) and the order of the lines are kept.

### Search

`/` or `J` opens a line in the place of the path: type a part of a station's
name (any case), BS deletes, Enter searches, ESC (or a click) stops. The
engine asks the Radio Browser directory for MP3 stations whose name has the
text, most listened first, and opens them as Internet radio/Search/<text>
(".." goes to the directory's home; "More stations..." at the end of a long
list). "No stations found" when there are none. It needs the cartridge's
WiFi (ESP-01) and engine 0.9.

![Search](images/picoamp_search.png)

### Full screen

Three pictures made from the engine's spectrum and levels, and the cover:

| Picture | What it is |
|---------|------------|
| Bars | 24 bars of 20 cells (40 steps), green to red, with peaks |
| Mirror | The bars from the middle up, and their reflection down |
| Plasma | A plasma (four sines) drawn once; its 12 colours turn round a colour wheel, faster when the music is louder, brighter with the bass |
| Cover | The cover, big (below) |

Left/Right, V or a click: the next picture. Z, ESC, Enter, BS or the right
button: back. The title is at the top, the picture's name and the time at the
bottom. The playback keys keep working.

### Cover

V a third time (after the spectrum and the oscilloscope) shows the cover of
the track that plays: 80 x 80 pixels in the left of the picture, 12 bars
(each the louder of two bands) beside it, the VU meters as always.

![The cover view](images/picoamp_cover.png)

* **Where the picture comes from:** the one in the MP3's ID3 tag (the front
  cover first), else an image in the track's folder: `cover.jpg`,
  `folder.jpg`, `front.jpg`, `album.jpg`, `albumart.jpg`,
  `AlbumArtSmall.jpg` (or `.jpeg`). JPEG only, baseline (a progressive JPEG
  shows NO COVER; the engine's log says why).
* **Online** (engine 0.16, the PicoAmp ROM: it has the memory; not with
  PICOAMP.COM): a **station's logo** (Radio Browser is asked for the
  station: by its id when it comes from the directory, else by its address,
  else by its exact name), the cover of the **song that plays on a
  station** ("Artist - Title", from the iTunes search), and the cover of a
  **file that has none** (by its tags: artist and album, else artist and
  title). The station plays at once; a picture comes when it is there
  (usually within a second or two). A song's cover shows over the logo; a
  song without one shows the logo again.
* **Every picture from the internet** comes through the
  [wsrv.nl](https://wsrv.nl/) image proxy as an 80 x 80 baseline JPEG
  (whatever it was: PNG, ICO, SVG, progressive JPEG; transparent parts on
  the player's navy), over plain HTTP, so the ESP-01's one TLS connection
  stays the station's and the music does not stop for it. The proxy gets
  the picture's address and nothing else.
* **Kept on the card:** what was found (and "there is none") is kept in
  `PICOAMP/LOGOS` and `PICOAMP/COVERS` (1.6 KB a picture), so it is not
  asked again. Delete the folders to have them fetched again.
* **Default pictures:** when nothing has a cover, one of three pictures
  (Copacabana, New York, Amsterdam; in the engine) shows, a new one at
  random for each track or station. More: put JPEG files (baseline, any
  size; 80 x 80 is enough) in `PICOAMP/DEFAULTS` on the card.
* **How many are kept:** at most 100 logos and 200 covers (`[cover]
  keeplogos=100`, `keepcovers=200`; 0 keeps all). Each copy has a number
  (the order it was kept in: the cartridge has no clock for the card's
  dates); when a folder has more, the oldest go, down to about 90 %, a few
  files a pass in the background. "No cover" notes count too, so a song
  without a cover is asked about again once it is among the oldest.
* **Switches** in PICOAMP.INI: `[cover] online=off` (nothing asked on the
  internet), `defaults=off` (NO COVER instead of a default picture),
  `rows=off` (one palette for the whole cover, as before 0.17), `rowearly=2`
  (below).

![A song's cover on a station](images/picoamp_songcover.png)
![A default picture](images/picoamp_default.png)

* **How it looks:** the engine makes it small and turns it into SCREEN 4
  cells: two colours in every 8 pixels of a row, dithered. The cover has
  colours of its own: five of the palette's entries (2, 7, 10, 13, 15) are
  chosen for it from the MSX2's 512, the other ten stay the player's (black,
  white, red, yellow, green, cyan, magenta, grey, blue, navy) and the cover
  uses them too.
* **Five colours for every row of cells** (`PICOAMP.ROM` with engine 0.17):
  the engine chooses the five for each of the 10 rows of cells (8 lines
  each), each row's starting from the row above, and puts a colour where the
  row above had the nearest one. A line interrupt sets them before each row
  (the entry, R#16, its two bytes: 20 OUTs). Faces, skies and reds look
  closer to the picture than with five for the whole cover. The switch must
  come on time: while the rows come, PICOAMP waits with what keeps
  interrupts off a while (a BIOS call, a row of text, the engine's picture
  data) until they are done; in the harness every row's switch then comes
  on time (the band's start and end may come up to 14 lines late, which
  shows nothing). The player's main loop goes round less often meanwhile
  (0.8 frames a round instead of 0.5); keys answer as fast. On a real MSX,
  if thin lines of wrong colours show at the top or bottom of the cover's
  rows, `[cover] rowearly` (0-7, the lines before a row its switch is asked
  for: 2) moves the switch; `rows=off` goes back to one palette.
* **The palette switch:** a line interrupt (the VDP's R#19, through the
  H.KEYI hook) switches to the cover's palette at line 4 and back at line
  128, so the rest of the screen keeps the player's colours. Everything on
  rows 0-5 and 16-22 uses only the ten entries that stay, so a switch that
  comes late (interrupts are off for a while in the mouse's BIOS call or a
  row of text: 29 lines at most in the harness) changes nothing you can
  see. The switch is off while anything else is over the picture (the
  equalizer, the help page, a page, the full screen).
* **The engine's side:** a new track: the picture is found and decoded at
  once (TJpgDec, made 1/2, 1/4 or 1/8 as big while it decodes), then turned
  into cells in steps in the main loop, so the music does not wait. A
  folder's image is made once for all its tracks. The memory (51 KB) is the
  arena's in the PicoAmp ROM; with PICOAMP.COM (37 KB) it is the stream
  ring's while a file plays (there a station has no cover). `COVER_SETUP` tells it the palette and the free
  entries, `COVER_GET` gives the cover (1632 bytes, then 182 for the rows' colours (0.17), sent from the engine's
  window to VRAM directly), `ST_COVER_GEN`/`ST_COVER_STATE` in the status
  say when there is a new one.

* **Full screen (Z, then Left/Right):** COVER shows the cover big. With
  `PICOAMP.ROM` and engine 0.17 in SCREEN 8 (256 colours, as the pictures
  page): the file's own picture again from the file, the default pictures
  whole (Copacabana, New York, Amsterdam, 282 x 159 in the engine), a
  picture from the internet fetched again through the proxy at up to
  281 x 192 (iTunes' covers at 600 x 600 before that), fitted with the MSX's
  dot shape and dithered. A new cover (the next track, a new song on a
  station) comes when the engine has it. `PICOAMP.COM`: twice as big (160 x
  160 pixels), with its palette for the whole screen.

![The cover full screen](images/picoamp_fullcover.png)

### Equalizer screen

Five sliders (60 Hz, 250 Hz, 1 kHz, 4 kHz, 12 kHz, -12 to +12 dB) and the
left/right balance. The chosen slider is yellow and its value is shown under
the picture.

| Key | Action |
|-----|--------|
| Left / Right | Choose a band, or the balance (the last one) |
| Up / Down | 1 dB up / down (balance: 5 steps right / left) |
| 0 | Back to 0 dB (balance: centre) |
| E | Next preset |
| G / ESC / Enter / BS | Close |

The other playback keys work as well. The engine keeps the setting until the
cartridge is switched off. PicoPlay in SymbOS sets its own saved setting when
it starts.

## Mouse

A mouse in either port is used as soon as it moves. An arrow appears.

* **List:** click an entry to choose it, click it again to open or play it.
  The arrows on the right page up and down. Clicking the path line, or the
  right button, goes to the parent folder.
* **Bottom row:** previous, 10 s back, play, pause, stop, 10 s forward, next,
  SHF, REP, EQ (opens the equalizer), and the volume meter (click where you
  want it).
* **Seek bar:** click to jump there.
* **Picture:** click it or its label to switch spectrum / oscilloscope / cover.
  Clicking the preset name opens the equalizer.
* **Equalizer:** drag a slider or the balance (it snaps to the centre near
  the middle). Clicking the preset name picks the next one, the right button
  closes the screen.
* **? box** in the title bar: the help page (a click or any key closes it).
* **Close box** in the title bar: quit.
* **Help page:** a click closes it. **Full screen:** a click is the next
  picture, the right button goes back.

An empty port (or a joystick) is not taken for a mouse: a mouse is used only
after it has reported standing still once.

![Mouse on the equalizer](images/picoamp_mouse.png)

## How it works

* SCREEN 4 (MSX2 pattern mode) with the name table set to 0..255 three times.
  Every screen cell gets a pattern of its own, so the screen works like a
  bitmap with two colours per 8-pixel row. Text is the MSX font from the BIOS,
  moved one pixel right. The mouse pointer is two 8x8 sprites (the arrow and
  its shadow). The palette is set by the program and restored on exit.
* Each frame PICOAMP maps the engine into page 1 once, reads the display
  generation and, when the engine has new data, copies its visualisation
  block (`4C00h`: levels, peaks, VU, scope samples). The status block is
  copied only when the display generation has changed. Bars whose level and
  peak did not change are skipped; of the others only the cells between the
  old and the new top are redrawn.
* The oscilloscope and the equalizer are drawn into a 192 x 80 pixel buffer
  in RAM, in the order of the pattern table, so each row of cells goes to the
  VDP in one run. The scope takes its old trace off and puts the new one on,
  then sends the buffer. A change on the equalizer redraws only that slider.
* 6-pixel text is put together in a row buffer (a guard cell on each side)
  and sent as the cells' patterns. A ticker, when it gets its turn, draws
  its text round and round into 8 strips shifted 0-7 pixels, one strip a
  pass during its still second; then each step only copies 8 bytes a cell
  from the right strip to the VDP.
* The plasma's colours are palette entries, so it changes 12 palette entries
  a picture and nothing in VRAM.
* The engine computes the data on core 1 of the RP2350: a 512-point FFT plus a
  second FFT at a quarter of the rate for the low bands. It updates about 50
  times a second. See `engine/pva_viz.c` and the `PVA_VIZ_*` offsets in
  `engine/pva_proto.h`. Any MSX program can read this block.

### Page modules

The clock, weather, news, markets, lyrics and game link pages are modules (`clock.asm`, `weather.asm`,
`news.asm`, `markets.asm`, `lyrics.asm`, `gamelink.asm`): each is assembled to run at the ticker strips' buffer (7 KB in
page 2, free while a page shows) and copied there when the page opens. Each
starts with a table of jumps (open, tick, frame, keys, info, click, leave)
that the main program calls. In the COM file they come after the program; in
the ROM they are banks 1, 2 and 3 (the markets page shares bank 3 with the news; page 1 shows bank n when 6000h is
written n, as an ASCII16 mapper; the firmware does this for ROM type 23). So
the main program stays within its limits: below 4000h in the COM file, 16 KB
of ROM. The markets page draws its text itself in SCREEN 6 (`g6_draw` in `markets.asm`: two
6-dot characters are 3 bytes of the picture, from a table of each glyph row's
12 bits, and a colour byte per cell; a row of 80 takes about 30 ms) and uses no
sprites (the mouse pointer is not drawn there). The news page switches the VDP to TEXT 2 itself (the patterns at
1000h, the names at 0000h, the blink bits for the bars at 0A00h) and calls
`screen_init` when it closes. The weather page draws its pictures from circles and lines into
three layers in the scope's buffer, and puts them together for each step of
the animation.

## Building

```
python3 gen_digits.py > digits.inc      # 7-segment digits (already generated)
./build.sh                              # tables.inc, PICOAMP.COM, PICOAMP.ROM and
                                        # loadrom.pio/tool/src/picoamp_rom.h
```

`build.sh` runs `sjasmplus --raw=PICOAMP.COM picoamp.asm` and
`sjasmplus -DROMBUILD --raw=PICOAMP.ROM picoamp.asm` (both include
`clock.asm`, `weather.asm` and `news.asm`).

PICOAMP.COM is about 26 KB: the program (14 KB) in page 0, below 4000h (page
1 is switched to the engine), then the three pages. Its buffers are in page 2, from 8000h to below C000h; the program
says so and stops when MSX-DOS leaves less room.

### Tests

`test/z80_picoamp.c` runs PICOAMP.COM in a Z80 emulator against the host
build of the Audio Engine (a disk image takes the place of the SD card). It
emulates BDOS keys, the slot BIOS calls, a mouse in port 1 and the VDP, and it
saves VRAM. `test/vram2png.py` turns the saved VRAM into a picture, sprites
included.

```
gcc -O2 -w -I<z80 dir> -o test/z80_picoamp test/z80_picoamp.c <z80 dir>/z80.c libpva_host.a -lm
./test/z80_picoamp PICOAMP.COM card.img "/MUSIC" "}^......}^...." 16 vram.bin font_us.asm
python3 test/vram2png.py vram.bin screen.png
```

Each key in the key string is half a second: `{` up, `}` down, `<` left,
`>` right, `^` Enter, `_` BS, `.` nothing, other characters as they are.
The harness also has the VDP's line interrupt (a line is 1/262 of a frame;
the interrupt runs the program's H.KEYI hook as the BIOS would) and keeps
the palette of every line of the last frame, which `vram2png.py` uses: the
cover view's screenshots show the palette switch as the screen would. At
the end it says how many lines after the asked one each palette was
complete; `PICOAMP_LATE=1` lists the late ones with the program's address,
`PICOAMP_LOG=1` prints the engine's log.
`PICOAMP_MOUSE="t:x,y,b;..."` moves the mouse to (x, y) from t seconds on with
buttons b held (1 left, 2 right). `PICOAMP_DUMP="addr,len;..."` prints memory
at the end. The harness prints how many frames each main loop pass took and
how quickly each key was answered, and how busy the Z80 is and how much it
reads and writes its RAM. On a 3.58 MHz Z80 a pass takes about 1.1 frames
with the spectrum (the Z80 is idle 75% of the time), about 1.5 with the
oscilloscope; equalizer changes are answered in 1-3 frames.
`PICOAMP_PROF=file` writes a profile (program counter samples),
`PICOAMP_COUNT="addr,..."` counts how often addresses are run,
`PICOAMP_TRACE=1` prints every engine command with its result,
`PICOAMP_RTC="2026-10-29 21:00:00"` sets the emulated MSX2 clock chip. The harness
also answers the MSX-DOS 2 file calls (open, create, read, write, close and
`PROGRAM`) on the card image, through the engine's own FatFs, and saves the
palette after VRAM so the plasma's picture shows its real colours.

Keeping the Z80 idle matters on the cartridge: in MSX-DOS the main RAM is
the cartridge's 1 MB mapper, in PSRAM behind the same RP2350 cache the
decoder runs from. So PICOAMP draws only what changed, copies the engine's
data only when the engine has new data, and draws the oscilloscope 25 times a
second.

`PICOAMP_MATRIX="t:row,value;..."` sets rows of the keyboard matrix from t seconds on (SNSMAT,
the ROM), `PICOAMP_JOY="t:value;..."` joystick port A (PSG register 14). With `test/game_fake.c`
linked in place of `engine/pva_game.c` the engine answers the game link as PicoAmp for
Windows would (20 games) and prints every input the page sends, e.g.
`PICOAMP_MATRIX="12:2,0xBF;13:2,0xFF;13.5:7,0xAF;15.5:7,0xFF" ./z80_picoamp PICOAMP.ROM card.img "" "........K..}}^............S.." 18 v.bin font.asm`.

`test/mkimg_picoamp.c` makes a card image with long file names and long tags
(for the tickers). `test/fatput.c` copies files into a card image, for
example PICOAMP.COM into the disk of an openMSX test machine.

## Mock-ups

`mockups/mockup.py` draws the design ideas under the VDP's limits: MSX2
MUBScope/Winamp (built), an MSX1 version of it, and an MSX2 Synthesaurus-style
layout.

## Ideas for later

An MSX1 version, more full screen pictures (a big oscilloscope, stars that
jump with the bass), a peak-hold setting for the spectrum.
