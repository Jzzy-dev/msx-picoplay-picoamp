;==============================================================================
; gamelink.asm - PICOAMP's Game link page (K), a page module (see clock.asm);
; the ROM only, engine 0.26 and the USB cable to PicoAmp for Windows.
;
; PicoLink's menu, this MSX's own: the labels, the cursor and the scrolling are
; here, so moving through the menu is instant and sends nothing. PicoAmp for
; Windows only answers what is its (PVA_C_GAME's requests):
;   8 KMENU  the MSX's ID bytes, act, item, arg. act 0: the values (its console
;            opens; a game waits), 1: item's value changed (arg 1 the next, 255
;            the one before), 2: Enter on item (Start, Back to the game, Reset),
;            3: back to PicoAmp (a game goes on), 4: the cursor is on item (the
;            window's bar follows; no answer waited for), 5: only the values.
;            Answer: u8 the act, u8 flags (bit 0 a game runs, bit 1 the menu is
;            open), u8 the window's bar (its item), u8 a count of the window's own
;            keys, u8 count, each item shown (u8 its number, its value, 0-ended).
;            Now and then (no key for a while) the page asks for the values (5):
;            what the PC's window changed shows here too (only the rows changed),
;            and where its bar went when its keys moved it
;   9 KFILES act, item, u16 index. act 0: its list (at the one chosen), 1: the
;            entries from index, 2: choose entry index. Answer: u8 1 chosen, else
;            0, u16 entries, u16 the one chosen, u16 the first, u8 count, the
;            folder, the entries (0-ended each), at most 16
; A game started plays on the PC (picture and sound there); this MSX is then its
; keyboard and joysticks (request 1: the 11 rows of the matrix, port A, port B,
; whenever they change). Hold SELECT + STOP: the menu again (the game waits).
; ESC in the menu: back to PicoAmp (a game goes on), at any time.
;==============================================================================

C_GAME   equ #5C
GQ_INPUT equ 1
GQ_KMENU equ 8
GQ_KFILES equ 9
SNSMAT   equ #0141
KILBUF   equ #0156
CLIKSW   equ #F3DB
PSG_A    equ #A0
PSG_W    equ #A1
PSG_R    equ #A2
GL_KEEP  equ 30                 ; interrupts after which the same input goes again
GL_HOLD  equ 60                 ; SELECT + STOP held this long: the menu
GL_WAIT  equ 120                ; interrupts an answer may take
GL_POLL  equ 20                 ; interrupts between asking for the values (the window's changes)
GL_QUIET equ 10                 ; ... and since the last key
GL_INPUT_N equ 13               ; 11 rows, port A, port B
GL_ROWS  equ 20                 ; the menu's rows (2-21)
GL_FROWS equ 16                 ; a list's rows (4-19), as many as an answer has
GL_VAL   equ 26                 ; a value's room (25 letters, 0)
GL_ENT   equ 42                 ; an entry's room (41, 0)
M_MENU   equ 0                  ; the page's modes
M_FILES  equ 1
M_PLAY   equ 2
M_OFF    equ 3                  ; no link (or an old engine): ESC only
C_SEL    equ NAVY*16+CYAN
C_LBL    equ WHITE*16+NAVY
C_VALC   equ GREY*16+NAVY
C_ACT    equ YELLOW*16+NAVY
C_BAR    equ WHITE*16+BLUE_D
C_HLP    equ GREY*16+NAVY

mod_game:
        jp gl_open              ; the jump table (M_OPEN ...)
        jp gl_tick
        jp gl_ret
        jp gl_keys
        jp gl_info
        jp gl_ret
        jp gl_leave

;------------------------------------------------------------------------------
gl_open:
        call cls
        call setpal
        xor a
        ld (gl_on),a
        ld (gl_sel),a
        ld (gl_top),a
        ld (gl_n),a
        ld (gl_kitem),a
        ld (gl_karg),a
        ld a,M_OFF
        ld (gl_mode),a
        ld a,(CLIKSW)
        ld (gl_click),a
        call gl_info
        call gl_head
        ld a,(eng_minor)
        cp 26
        jr nc,.new
        ld hl,txt_gl_old
        jp gl_note
.new:   ld a,1
        ld (gl_on),a
        ; the values (PicoAmp for Windows opens its console)
        xor a
        call gl_kmenu
        jp c,gl_nolink
        ld a,M_MENU
        ld (gl_mode),a
        jp gl_menu

gl_ret: ret

gl_info:
        jp pg_row0

; the page's head (row 1)
gl_head:
        ld hl,txt_gl_head
        ld de,#0100
        ld b,32
        ld c,YELLOW*16+BLUE_D
        jp text6s

; a note in the middle (the menu not here)
gl_note:
        push hl
        call gl_blank
        pop hl
        ld de,#0C00
        ld b,32
        ld c,YELLOW*16+NAVY
        jp text6s

; no link: what to do
gl_nolink:
        ld a,M_OFF
        ld (gl_mode),a
        ld hl,txt_gl_nocable
        call gl_note
        ld hl,txt_gl_esc
        ld de,#0E00
        ld b,32
        ld c,C_HLP
        jp text6s

; the page closes (or another comes): a game's keys let go; PicoAmp for Windows told (a game goes on)
gl_leave:
        ld a,(gl_on)
        or a
        ret z
        xor a
        ld (gl_on),a
        ld a,(gl_click)
        ld (CLIKSW),a
        ld a,(gl_mode)
        cp M_PLAY
        call z,gl_letgo
        ld a,(gl_mode)
        cp M_OFF
        ret z
        call gl_kreq
        ld a,3                  ; (back to PicoAmp: no answer waited for)
        ld (gl_req+4),a
        ld a,7
        jp gl_send

;------------------------------------------------------------------------------
; the engine: the request at gl_req (length A) sent, the last answer read (reply)
gl_send:
        ld (args),a
        or a
        jr z,.n
        ld c,a
        ld b,0
        ld hl,gl_req
        ld de,args+1
        ldir
.n:     ld a,(args)
        ld c,a
        ld b,0
        inc c
        ld a,C_GAME
        jp cmd

; gl_ask: the request at gl_req (length A) and its answer (the same request in reply+6); CF: none
; (no link, or PicoAmp for Windows did not answer)
gl_ask: push af                 ; the answers' count before it (its answer may come at once)
        xor a
        call gl_send
        pop bc
        jr c,.no
        ld a,(reply)
        or a
        jr z,.no
        ld a,(reply+2)
        ld (gl_gen),a
        ld hl,(JIFFY)
        ld (gl_t),hl
        ld a,b
        call gl_send            ; the request
        jr c,.no
        jr .k
.w:     halt
        xor a                   ; (the answer only)
        call gl_send
        jr c,.no
.k:
        ld a,(reply)
        or a
        jr z,.no
        ld a,(reply+2)
        ld hl,gl_gen
        cp (hl)
        jr z,.t
        ld a,(reply+6)
        ld hl,gl_req
        cp (hl)
        jr nz,.t
        ld a,(reply+4)          ; (an answer that says nothing: not this one)
        ld hl,reply+5
        or (hl)
        jr z,.t
        ld a,(gl_req)           ; KMENU: the act it answers must be this one's
        cp GQ_KMENU
        jr nz,.y
        ld hl,reply+8
        xor a
        ld bc,0
        cpir
        ld a,(gl_req+4)
        cp (hl)
        jr nz,.t
.y:     or a                    ; (CF 0)
        ret
.t:     ld hl,(JIFFY)
        ld de,(gl_t)
        or a
        sbc hl,de
        ld de,GL_WAIT
        or a
        sbc hl,de
        jr c,.w
.no:    scf
        ret

; gl_kreq: KMENU's first bytes (act, item, arg go at gl_req+4 ...)
gl_kreq:
        ld a,GQ_KMENU
        ld (gl_req),a
        ld a,(#002B)            ; this MSX's ID bytes
        ld (gl_req+1),a
        ld a,(#002C)
        ld (gl_req+2),a
        ld a,(#002D)
        ld (gl_req+3),a
        ret

; gl_kmenu: KMENU act A (item gl_kitem, arg gl_karg), the values kept; CF: no answer
gl_kmenu:
        push af
        call gl_kreq
        pop af
        ld (gl_req+4),a
        ld a,(gl_kitem)
        ld (gl_req+5),a
        ld a,(gl_karg)
        ld (gl_req+6),a
        ld a,7
        call gl_ask
        ret c
        ; after the PC's line (its state: kept for the status row): the act, flags, the window's bar,
        ; its count of keys, count, the items
        ld a,(gl_n)
        ld (gl_n0),a
        ld hl,reply+8
        call gl_line
        inc hl                  ; (the act)
        ld a,(hl)
        ld (gl_flags),a
        inc hl
        ld a,(hl)
        ld (gl_bar),a
        inc hl
        ld a,(hl)
        ld (gl_pcv),a
        inc hl
        ld a,(hl)
        cp 32
        jr c,.cn
        ld a,32
.cn:    ld (gl_n),a
        inc hl
        or a
        ret z
        ld b,a
        ld de,gl_ids
        ld ix,gl_buf
.it:    ld a,(hl)
        ld (de),a
        inc hl
        inc de
        push de
        push ix
        pop de
        ld c,GL_VAL-1
        call gl_copy
        ld de,GL_VAL
        add ix,de
        pop de
        djnz .it
        ; each item's mark (its number and value added up): a row is drawn again only when it changed
        ld a,(gl_n)
        ld b,a
        ld hl,gl_ids
        ld de,gl_buf
        ld ix,gl_hash
.h:     push bc
        ld a,(hl)
        ld c,a
        push de
.hc:    ld a,(de)
        or a
        jr z,.he
        rlc c
        add a,c
        ld c,a
        inc de
        jr .hc
.he:    pop de
        ld a,c
        ld (ix+0),a
        inc ix
        inc hl
        push hl
        ld hl,GL_VAL
        add hl,de
        ex de,hl
        pop hl
        pop bc
        djnz .h
        or a
        ret

; gl_line: HL a 0-ended line, kept in gl_status (40 letters at most); HL after it
gl_line:
        ld de,gl_status
        ld c,40
        ; fall through

; gl_copy: HL a 0-ended text to DE (C letters at most, the rest left out, 0-ended); HL after it
gl_copy:
        ld a,(hl)
        inc hl
        or a
        jr z,.e
        dec c
        jr z,.s
        ld (de),a
        inc de
        jr gl_copy
.s:     inc c                   ; (too long: past the rest)
        jr gl_copy
.e:     ld (de),a
        ret

;------------------------------------------------------------------------------
; the menu drawn (rows 2-21: the items; 22 help; 23 the PC's state)
gl_menu:
        call gl_head
        ld a,(gl_n)             ; (the one chosen: in the list)
        or a
        jr z,.s
        ld c,a
        ld a,(gl_sel)
        cp c
        jr c,.s
        ld a,c
        dec a
        ld (gl_sel),a
.s:     call gl_seen
        ld b,GL_ROWS
        ld c,0
.r:     push bc
        ld a,(gl_top)
        add a,c
        call gl_item
        pop bc
        inc c
        djnz .r
        ld hl,txt_gl_help
        ld de,#1600
        ld b,32
        ld c,C_HLP
        call text6s
        ; fall through
gl_stat:
        ld hl,gl_status
        ld de,#1700
        ld b,32
        ld c,C_BAR
        jp text6s

; gl_refresh: after the values came: the rows changed drawn again (all of them when the items did)
gl_refresh:
        ld a,(gl_n)
        ld hl,gl_n0
        cp (hl)
        jp nz,gl_menu
        call gl_seen
        jp nz,gl_menu
        ld a,(gl_n)
        or a
        jp z,gl_stat
        ld b,a
        ld c,0
.r:     push bc
        ld hl,gl_hash           ; changed since it was drawn?
        ld e,c
        ld d,0
        add hl,de
        ld a,(hl)
        ld hl,gl_hdrawn
        add hl,de
        cp (hl)
        jr z,.n
        ld a,c
        call gl_item
.n:     pop bc
        inc c
        djnz .r
        jp gl_stat

; gl_seen: the top moved so the one chosen shows; NZ: it moved
gl_seen:
        ld a,(gl_top)
        ld b,a
        ld a,(gl_sel)
        cp b
        jr nc,.lo
        ld (gl_top),a
        or 1
        ret
.lo:    sub b
        cp GL_ROWS
        jr c,.ok
        ld a,(gl_sel)
        sub GL_ROWS-1
        ld (gl_top),a
        or 1
        ret
.ok:    xor a
        ret

; gl_item: item A drawn in its row (none: the row empty)
gl_item:
        ld c,a
        ld a,(gl_top)
        ld b,a
        ld a,c
        sub b
        ret c
        cp GL_ROWS
        ret nc
        add a,2
        ld d,a                  ; D: its row
        ld e,0
        ld a,c
        ld hl,gl_n
        cp (hl)
        jr c,.it
        ld hl,txt_gl_blank      ; (past the end)
        ld b,32
        ld c,C_LBL
        jp text6s
.it:    push de
        ld (gl_ix),a
        ld e,a                  ; (its mark: as drawn)
        ld d,0
        ld hl,gl_hash
        add hl,de
        ld b,(hl)
        ld hl,gl_hdrawn
        add hl,de
        ld (hl),b
        ld a,(gl_ix)
        ld e,a                  ; its value: gl_buf + A * GL_VAL
        ld d,0
        ld hl,0
        ld b,GL_VAL
.m:     add hl,de
        djnz .m
        ld de,gl_buf
        add hl,de
        ld (gl_p),hl
        ld hl,gl_ids
        ld a,(gl_ix)
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)               ; its number: its label
        ld (gl_id),a
        call gl_label
        ld a,(gl_ix)            ; its colours
        ld c,a
        ld a,(gl_sel)
        cp c
        ld a,C_SEL
        jr z,.col
        ld a,(gl_id)
        cp 2
        ld a,C_ACT
        jr c,.col
        ld a,C_LBL
.col:   ld (gl_c),a
        ld c,a
        pop de
        push de
        ld b,15
        call text6s             ; the label (cells 0-14)
        pop de
        ld e,15
        ld b,17
        ld hl,(gl_p)
        ld a,(gl_c)
        ld c,a
        cp C_LBL
        jp nz,text6s
        ld c,C_VALC
        jp text6s               ; the value (cells 15-31)

; gl_label: item number A: its label in HL
gl_label:
        or a
        jr nz,.n
        ld a,(gl_flags)
        bit 0,a
        ld hl,txt_gl_start
        ret z
        ld hl,txt_gl_back
        ret
.n:     cp GL_LABELS
        jr c,.k
        ld hl,txt_gl_blank
        ret
.k:     add a,a
        ld e,a
        ld d,0
        ld hl,gl_labels
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret

; the menu's keys: the cursor here; a value's change, Enter: asked of the PC
gl_mkey:
        ld hl,(JIFFY)           ; (a key: the values are not asked for meanwhile)
        ld (gl_tkey),hl
        cp 30
        jr z,.up
        cp 31
        jr z,.dn
        cp 28
        jr z,.rt
        cp 29
        jr z,.lf
        cp 13
        jr z,.ok
        cp ' '
        jr z,.ok
        cp 27
        jp z,fs_close           ; (ESC: back to PicoAmp, a game goes on)
        ret
.up:    ld a,(gl_sel)
        or a
        ret z
        ld c,a
        dec a
        jr .mv
.dn:    ld a,(gl_n)
        ld b,a
        ld a,(gl_sel)
        ld c,a
        inc a
        cp b
        ret nc
.mv:    ld (gl_sel),a           ; two rows drawn again (or the list, scrolled)
        push bc
        call gl_tellbar
        call gl_seen
        pop bc
        jp nz,gl_menu
        ld a,c
        call gl_item
        ld a,(gl_sel)
        jp gl_item
.rt:    ld a,1
        jr .ch
.lf:    ld a,255
.ch:    ld (gl_karg),a
        call gl_curid
        cp 2
        ret c                   ; (Start, Reset: no value)
        ld (gl_kitem),a
        call gl_isfile
        ret z                   ; (a file: Enter)
        cp 25
        ret z                   ; (Keyboard: the MSX's)
        ld a,1
        call gl_kmenu
        jp c,gl_nolink
        jp gl_refresh           ; (its row; all of them when the items changed)
.ok:    call gl_curid
        ld (gl_kitem),a
        cp 2
        jr c,.do
        call gl_isfile
        jp z,gl_fopen
        ld a,1
        jr .ch
.do:    ld a,2                  ; Start, Back to the game, Reset
        call gl_kmenu
        jp c,gl_nolink
        jp gl_play

; gl_tellbar: the PC's window told where the cursor is (KMENU 4, no answer waited for)
gl_tellbar:
        call gl_kreq
        ld a,4
        ld (gl_req+4),a
        call gl_curid
        ld (gl_req+5),a
        xor a
        ld (gl_req+6),a
        ld a,7
        jp gl_send

; gl_poll: now and then in the menu (no key for a while): the values again (KMENU 5); what the
; window changed drawn, its bar followed when its keys moved it, a game it started: this MSX plays it
gl_poll:
        ld hl,(JIFFY)
        ld de,(gl_tkey)
        or a
        sbc hl,de
        ld de,GL_QUIET
        or a
        sbc hl,de
        ret c
        ld hl,(JIFFY)
        ld de,(gl_tp)
        or a
        sbc hl,de
        ld de,GL_POLL
        or a
        sbc hl,de
        ret c
        ld hl,(JIFFY)
        ld (gl_tp),hl
        ld a,(gl_pcv)
        ld (gl_pcv0),a
        ld a,(gl_sel)
        ld (gl_sel0),a
        ld a,5
        call gl_kmenu
        jp c,gl_nolink
        ld a,(gl_flags)         ; a game the window started (its menu closed): play it
        and 3
        cp 1
        jp z,gl_play
        ld a,(gl_pcv)           ; the window's keys moved its bar: here too
        ld hl,gl_pcv0
        cp (hl)
        jr z,.d
        ld a,(gl_n)
        or a
        jr z,.d
        ld b,a
        ld c,0
        ld hl,gl_ids
        ld a,(gl_bar)
.f:     cp (hl)
        jr z,.got
        inc hl
        inc c
        djnz .f
        jr .d
.got:   ld a,c
        ld (gl_sel),a
        call gl_refresh         ; (the values; then the two rows of the bar)
        ld a,(gl_sel0)
        call gl_item
        ld a,(gl_sel)
        jp gl_item
.d:     jp gl_refresh

; gl_curid: A = the chosen item's number
gl_curid:
        ld a,(gl_sel)
        ld e,a
        ld d,0
        ld hl,gl_ids
        add hl,de
        ld a,(hl)
        ret

; gl_isfile: item A chosen from a list (the game, cartridge 2, the machine, the hard disk, floppy A)? Z
gl_isfile:
        cp 2
        ret z
        cp 3
        ret z
        cp 5
        ret z
        cp 14
        ret z
        cp 15
        ret

;------------------------------------------------------------------------------
; a list (KFILES): row 2 what it is for, 3 its folder, 4-19 the entries (the 16 an answer has)
gl_fopen:
        ld a,M_FILES
        ld (gl_mode),a
        xor a                   ; (open: at the one chosen now)
        ld hl,0
        call gl_kfiles
        jp c,gl_nolink
        jp gl_files

; gl_kfiles: KFILES act A, index HL; the list kept (CF: no answer; gl_fdone 1: chosen)
gl_kfiles:
        ld (gl_req+1),a
        ld (gl_req+3),hl
        ld a,GQ_KFILES
        ld (gl_req),a
        ld a,(gl_kitem)
        ld (gl_req+2),a
        ld a,5
        call gl_ask
        ret c
        ld hl,reply+8
        xor a
        ld bc,0
        cpir                    ; (past the PC's line)
        ld a,(hl)
        ld (gl_fdone),a
        or a
        ret nz
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (gl_ftot),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (gl_fsel),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (gl_ffirst),de
        ld a,(hl)
        cp GL_FROWS+1
        jr c,.c
        ld a,GL_FROWS
.c:     ld (gl_fn),a
        inc hl
        call gl_line            ; its folder (kept as the status line)
        ld a,(gl_fn)            ; the entries, GL_ENT each
        or a
        ret z
        ld b,a
        ld de,gl_buf
.e:     push bc
        push de
        ld c,GL_ENT-1
        call gl_copy
        pop de
        push hl
        ld hl,GL_ENT
        add hl,de
        ex de,hl
        pop hl
        pop bc
        djnz .e
        or a
        ret

; the list drawn
gl_files:
        call gl_head
        ld a,(gl_kitem)         ; what it chooses: the item's label (row 2)
        call gl_label
        ld de,#0200
        ld b,32
        ld c,C_ACT
        call text6s
        ld hl,gl_status         ; its folder (row 3)
        ld de,#0300
        ld b,32
        ld c,C_HLP
        call text6s
        ld b,GL_FROWS
        ld c,0
.r:     push bc
        ld a,c
        call gl_fent
        pop bc
        inc c
        djnz .r
        ld hl,txt_gl_blank
        ld de,#1400
        ld b,32
        ld c,C_LBL
        call text6s
        ld hl,txt_gl_blank
        ld de,#1500
        ld b,32
        ld c,C_LBL
        call text6s
        ld hl,txt_gl_fhelp
        ld de,#1600
        ld b,32
        ld c,C_HLP
        call text6s
        ld hl,txt_gl_blank
        ld de,#1700
        ld b,32
        ld c,C_BAR
        jp text6s

; gl_fent: entry A of those here (row 4 + A)
gl_fent:
        ld (gl_ix),a
        add a,4
        ld d,a
        ld e,0
        ld a,(gl_ix)
        ld hl,gl_fn
        cp (hl)
        jr c,.e
        ld hl,txt_gl_blank
        ld b,32
        ld c,C_LBL
        jp text6s
.e:     push de
        ld e,a                  ; its text: gl_buf + A * GL_ENT
        ld d,0
        ld hl,0
        ld b,GL_ENT
.m:     add hl,de
        djnz .m
        ld de,gl_buf
        add hl,de
        ld (gl_p),hl
        ld hl,(gl_ffirst)       ; the chosen one: its colours
        ld a,(gl_ix)
        ld e,a
        ld d,0
        add hl,de
        ld de,(gl_fsel)
        or a
        sbc hl,de
        ld c,C_SEL
        jr z,.c
        ld c,C_LBL
.c:     pop de
        ld hl,(gl_p)
        ld b,32
        jp text6s

; the list's keys: the cursor here (other entries asked for), Enter asked of the PC, ESC back
gl_fkey:
        cp 30
        jr z,.up
        cp 31
        jr z,.dn
        cp 29
        jr z,.pu
        cp 28
        jr z,.pd
        cp 13
        jp z,.ok
        cp ' '
        jp z,.ok
        cp 27
        jr z,.back
        cp 8
        jr z,.back
        ret
.back:  ld a,M_MENU
        ld (gl_mode),a
        xor a                   ; (the values again: the list had their room)
        call gl_kmenu
        jp c,gl_nolink
        jp gl_menu
.up:    ld hl,(gl_fsel)
        ld a,h
        or l
        ret z
        dec hl
        jr .mv
.dn:    ld hl,(gl_fsel)
        inc hl
        ld de,(gl_ftot)
        push hl
        or a
        sbc hl,de
        pop hl
        ret nc
        jr .mv
.pu:    ld hl,(gl_fsel)
        ld de,GL_FROWS
        or a
        sbc hl,de
        jr nc,.mv
        ld hl,0
        jr .mv
.pd:    ld hl,(gl_fsel)
        ld de,GL_FROWS
        add hl,de
        ld de,(gl_ftot)
        push hl
        or a
        sbc hl,de
        pop hl
        jr c,.mv
        ld hl,(gl_ftot)
        ld a,h
        or l
        ret z
        dec hl
.mv:    ld de,(gl_fsel)         ; DE the one before
        ld (gl_fsel),hl
        push de
        call gl_here            ; still among those here?
        pop de
        jr c,.far
        push af                 ; two rows: the one before, the one now
        ex de,hl
        call gl_here
        call nc,gl_fent
        pop af
        jp gl_fent
.far:   ld hl,(gl_fsel)         ; the 16 it is among, asked for
        ld (gl_keep),hl
        ld a,l
        and #F0
        ld l,a
        ld a,1
        call gl_kfiles
        jp c,gl_nolink
        ld hl,(gl_keep)         ; (the one chosen here, not the PC's)
        ld (gl_fsel),hl
        jp gl_files
.ok:    ld a,2
        ld hl,(gl_fsel)
        call gl_kfiles
        jp c,gl_nolink
        ld a,(gl_fdone)
        or a
        jp z,gl_files           ; (a folder: its list)
        jp .back                ; chosen: the menu, its values again

; gl_here: entry HL among those here? NC and A its place; CF: not
gl_here:
        ld de,(gl_ffirst)
        or a
        sbc hl,de
        ret c
        ld a,h
        or a
        scf
        ret nz
        ld a,(gl_fn)
        dec a
        cp l                    ; (count - 1 < place: CF)
        ld a,l
        ret

;------------------------------------------------------------------------------
; the game plays: this MSX is its keyboard and joysticks
gl_play:
        ld a,M_PLAY
        ld (gl_mode),a
        xor a
        ld (CLIKSW),a           ; (the key click off: the keys are the game's)
        ld (gl_hold),a
        ld hl,gl_sent           ; (the first input goes at once)
        ld b,GL_INPUT_N
.s:     ld (hl),#AA
        inc hl
        djnz .s
        call gl_lclear
        call gl_blank
        call gl_head
        ld hl,txt_gl_play1
        ld de,#0800
        ld b,32
        ld c,C_HLP
        call text6s
        ld a,2                  ; (the game's name: item 2's value)
        call gl_valof
        ld de,#0A00
        ld b,32
        ld c,C_ACT
        call text6s
        ld hl,txt_gl_play2
        ld de,#0D00
        ld b,32
        ld c,C_LBL
        call text6s
        ld hl,txt_gl_play3
        ld de,#0E00
        ld b,32
        ld c,C_LBL
        call text6s
        ld hl,txt_gl_play4
        ld de,#1100
        ld b,32
        ld c,C_HLP
        call text6s
        ; while it plays, a loop of its own (as PicoLink's): each interrupt the keys and joysticks read and
        ; a change sent at once, a key let go too; PicoAmp's own pass would wait for its other work.
        ; SELECT + STOP held: the menu (the loop ends, PicoAmp's pass goes on)
.loop:  halt
        call KILBUF             ; (the keys typed for the game: not for PicoAmp's menu afterwards)
        call gl_ptick
        ld a,(gl_mode)
        cp M_PLAY
        jr z,.loop
        ret

; gl_valof: HL the value of item number A (none: empty)
gl_valof:
        ld c,a
        ld a,(gl_n)
        or a
        ld hl,txt_gl_blank
        ret z
        ld b,a
        ld hl,gl_ids
        ld de,gl_buf
.f:     ld a,(hl)
        cp c
        jr z,.y
        inc hl
        push hl
        ld hl,GL_VAL
        add hl,de
        ex de,hl
        pop hl
        djnz .f
        ld hl,txt_gl_blank
        ret
.y:     ex de,hl
        ret

; every key let go on the PC
gl_letgo:
        ld a,GQ_INPUT
        ld (gl_req),a
        ld hl,gl_req+1
        ld b,GL_INPUT_N
.u:     ld (hl),#FF
        inc hl
        djnz .u
        ld a,GL_INPUT_N+1
        jp gl_send

; rows 2-23 empty
gl_blank:
        ld d,2
        ld b,22
.c:     push bc
        push de
        ld hl,txt_gl_blank
        ld e,0
        ld b,32
        ld c,C_LBL
        call text6s
        pop de
        inc d
        pop bc
        djnz .c
        ret

; gl_lclear: nothing pressed yet since the last input
gl_lclear:
        ld hl,gl_lat
        ld b,GL_INPUT_N
.f:     ld (hl),#FF
        inc hl
        djnz .f
        ret

;------------------------------------------------------------------------------
; the keys: the menu's and the list's here; while a game plays, the PC's (from the matrix)
gl_keys:
        ld c,a
        ld a,(gl_mode)
        cp M_PLAY
        ret z                   ; (the game's: read from the matrix)
        cp M_FILES
        ld a,c
        jp z,gl_fkey
        ld a,(gl_mode)
        cp M_MENU
        ld a,c
        jp z,gl_mkey
        cp 27                   ; no link: ESC, BS or K back
        jp z,fs_close
        cp 8
        jp z,fs_close
        and #DF
        cp 'K'
        jp z,fs_close
        ld a,b
        jp keys_common

; each pass while a game plays: the keys and the joysticks when they changed (or again after a
; while); SELECT + STOP held: the menu
gl_tick:
        ld a,(gl_mode)
        cp M_MENU
        jp z,gl_poll
        cp M_PLAY
        ret nz
gl_ptick:
        call gl_latch
        ld a,(gl_cur+7)         ; SELECT (bit 6) and STOP (bit 4) held?
        and #50
        jr z,.held
        xor a
        ld (gl_hold),a
        jr .cmp
.held:  ld a,(gl_hold)
        or a
        jr nz,.h2
        inc a
        ld (gl_hold),a
        ld hl,(JIFFY)
        ld (gl_th),hl
        jr .cmp
.h2:    ld hl,(JIFFY)
        ld de,(gl_th)
        or a
        sbc hl,de
        ld de,GL_HOLD
        or a
        sbc hl,de
        jr c,.cmp
        call gl_letgo           ; the menu (the game waits)
        ld a,(gl_click)
        ld (CLIKSW),a
        ld a,M_MENU
        ld (gl_mode),a
        xor a
        ld (gl_sel),a
        ld (gl_top),a
        call gl_kmenu
        jp c,gl_nolink
        jp gl_menu
.cmp:   ld hl,gl_lat            ; what was down since the last pass (a short press too), then afresh:
        ld de,gl_now            ; a key let go goes the next pass
        ld bc,GL_INPUT_N
        ldir
        call gl_lclear
        ld hl,gl_now
        ld de,gl_sent
        ld b,GL_INPUT_N
.c:     ld a,(de)
        cp (hl)
        jr nz,.send
        inc hl
        inc de
        djnz .c
        ld hl,(JIFFY)           ; the same: again after a while
        ld de,(gl_tk)
        or a
        sbc hl,de
        ld de,GL_KEEP
        or a
        sbc hl,de
        ret c
        jr .go
.send:  ld hl,0                 ; (a key: the screensaver waits)
        ld (idle_s),hl
.go:    ld hl,gl_now
        ld de,gl_sent
        ld bc,GL_INPUT_N
        ldir
        ld hl,gl_now
        ld de,gl_req+1
        ld bc,GL_INPUT_N
        ldir
        ld hl,(JIFFY)
        ld (gl_tk),hl
        ld a,GQ_INPUT
        ld (gl_req),a
        ld a,GL_INPUT_N+1
        jp gl_send

; gl_latch: the keys now (gl_cur), and what was pressed since the last input (gl_lat: 0 bits kept)
gl_latch:
        call gl_scan
        ld hl,gl_cur
        ld de,gl_lat
        ld b,GL_INPUT_N
.l:     ld a,(de)
        and (hl)
        ld (de),a
        inc hl
        inc de
        djnz .l
        ret

; gl_scan: the 11 rows and the joysticks to gl_cur
gl_scan:
        ld hl,gl_cur
        ld c,0
.row:   ld a,c
        push bc
        push hl
        call SNSMAT
        pop hl
        pop bc
        ld (hl),a
        inc hl
        inc c
        ld a,c
        cp 11
        jr c,.row
        ; the joysticks: PSG register 15 chooses the port, 14 is read
        di
        ld a,15
        out (PSG_A),a
        in a,(PSG_R)
        ld e,a
        and #AF                 ; port A, its pins 6 and 7 high
        or #03
        out (PSG_W),a
        ld a,14
        out (PSG_A),a
        in a,(PSG_R)
        or #C0
        ld (hl),a
        inc hl
        ld a,15
        out (PSG_A),a
        ld a,e
        and #DF
        or #4C                  ; port B, its pins 6 and 7 high
        out (PSG_W),a
        ld a,14
        out (PSG_A),a
        in a,(PSG_R)
        or #C0
        ld (hl),a
        ld a,15
        out (PSG_A),a
        ld a,e
        out (PSG_W),a
        ei
        ret

;------------------------------------------------------------------------------
; the labels, by PicoAmp for Windows' item numbers (its console.c, I_xxx)
GL_LABELS equ 28
gl_labels:
        dw txt_gl_start, txt_gl_reset, gl_l2, gl_l3, gl_l4, gl_l5, gl_l6, gl_l7, gl_l8, gl_l9
        dw gl_l10, gl_l11, gl_l12, gl_l13, gl_l14, gl_l15, gl_l16, gl_l17, gl_l18, gl_l19
        dw gl_l20, gl_l21, gl_l22, gl_l23, gl_l24, gl_l25, gl_l26, gl_l27
txt_gl_start:   db " > Start",0
txt_gl_back:    db " > Back to the game",0
txt_gl_reset:   db " > Reset the MSX",0
gl_l2:  db " Game (cartridge 1)",0
gl_l3:  db " Cartridge 2",0
gl_l4:  db " Emulator",0
gl_l5:  db " Machine",0
gl_l6:  db " Video chip",0
gl_l7:  db " V9990 (GFX9000)",0
gl_l8:  db " RAM mapper",0
gl_l9:  db " Mapper in slot 3-3",0
gl_l10: db " SCC cartridge",0
gl_l11: db " FM-PAC (MSX-MUSIC)",0
gl_l12: db " MSX-AUDIO",0
gl_l13: db " Moonsound",0
gl_l14: db " Hard disk (IDE)",0
gl_l15: db " Floppy A",0
gl_l16: db " Network (UNAPI)",0
gl_l17: db " Sprites a line",0
gl_l18: db " Scanlines",0
gl_l19: db " Monitor ratio",0
gl_l20: db " Frequency",0
gl_l21: db " Full screen",0
gl_l22: db " Screen",0
gl_l23: db " BASIC width",0
gl_l24: db " Key click",0
gl_l25: db " Keyboard",0
gl_l26: db " Mouse",0
gl_l27: db " MSX keys: Windows",0

txt_gl_head:     db " PICOVERSE GAME LINK",0
txt_gl_help:     db " Up/Down Left/Right Enter   ESC: PicoAmp",0
txt_gl_fhelp:    db " Up/Down Left/Right: 16 Enter  ESC: back",0
txt_gl_nocable:  db " Needs the USB cable to PicoAmp for Windows",0
txt_gl_esc:      db " ESC: back to PicoAmp",0
txt_gl_play1:    db " The game plays on the PC:",0
txt_gl_play2:    db " This MSX is its keyboard and joysticks.",0
txt_gl_play3:    db " ESC is the game's here.",0
txt_gl_play4:    db " Hold SELECT + STOP: the menu",0
txt_gl_blank:    db 0
txt_gl_old:      db " The game link needs engine 0.26",0

gl_on:           db 0
gl_mode:         db 0
gl_click:        db 0
gl_gen:          db 0
gl_flags:        db 0
gl_n:            db 0
gl_n0:           db 0
gl_sel:          db 0
gl_top:          db 0
gl_ix:           db 0
gl_id:           db 0
gl_c:            db 0
gl_kitem:        db 0
gl_karg:         db 0
gl_hold:         db 0
gl_bar:          db 0
gl_pcv:          db 0
gl_pcv0:         db 0
gl_sel0:         db 0
gl_tkey:         dw 0
gl_tp:           dw 0
gl_fdone:        db 0
gl_fn:           db 0
gl_t:            dw 0
gl_tk:           dw 0
gl_th:           dw 0
gl_p:            dw 0
gl_ftot:         dw 0
gl_fsel:         dw 0
gl_ffirst:       dw 0
gl_keep:         dw 0
gl_req:          ds 16
gl_sent:         ds GL_INPUT_N
gl_cur:          ds GL_INPUT_N
gl_lat:          ds GL_INPUT_N
gl_now:          ds GL_INPUT_N
gl_status:       ds 41
gl_ids:          ds 32
gl_hash:         ds 32                  ; each item's mark (its number and value)
gl_hdrawn:       ds 32                  ; ... as its row was drawn
gl_buf:          ds 32*GL_VAL           ; the values (32 x GL_VAL), or a list's 16 entries (GL_ENT)
mod_game_end:
