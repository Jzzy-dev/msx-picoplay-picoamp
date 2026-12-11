;==============================================================================
; gamelink.asm - PICOAMP's Game link page (K), a page module (see clock.asm);
; the ROM only, engine 0.26 and the USB cable to PicoAmp for Windows.
;
; A game runs on the PC in openMSX (PicoAmp for Windows starts it), its picture
; and sound there; this MSX is its keyboard and joystick. The page lists the
; games in PicoAmp for Windows' games folder; Enter starts one and the page
; plays: from then on the whole keyboard (the matrix as it is, every key, also
; SHIFT, CTRL, GRAPH, CODE, STOP ...) and the joystick in port A go to the
; game, about 60 times a second when something changes (the engine:
; PVA_C_GAME). Holding SELECT and STOP together for a second comes back to the
; list; the game goes on until S stops it (or it is closed on the PC).
;
;   row 0       what plays (the music player's line)
;   row 1       GAME LINK
;   rows 3-18   the games (16 a page)
;   row 20      the PC's line: the game that runs, or why none can
;   row 22      the keys
;
; Keys (the list): Up/Down, Left/Right a page, Enter start the game and play,
; P play the game that runs, S stop it, ESC / BS / K back; the music keys.
;==============================================================================

C_GAME   equ #5C
GQ_INPUT equ 1
GQ_LIST  equ 2
GQ_START equ 3
GQ_STOP  equ 4
GQ_STATUS equ 5
GS_RUNNING equ 1
SNSMAT   equ #0141
CLIKSW   equ #F3DB
PSG_A    equ #A0
PSG_W    equ #A1
PSG_R    equ #A2
GL_TOP   equ 3                  ; the list's first row
GL_N     equ 16                 ; games a page
GL_W     equ 40                 ; a name's place (39 letters and a 0)
GL_ASK   equ 20                 ; interrupts between status questions
GL_KEEP  equ 30                 ; interrupts after which the same input goes again
GL_HOLD  equ 50                 ; SELECT + STOP this long: back to the list
GL_INPUT_N equ 13               ; 11 rows, port A, port B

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
        ld (gl_play),a
        ld (gl_here),a
        ld (gl_first),a
        ld (gl_first+1),a
        ld (gl_sel),a
        ld (gl_sel+1),a
        ld (gl_total),a
        ld (gl_total+1),a
        ld a,#FE
        ld (gl_link),a          ; (the first answer draws)
        ld a,#FF
        ld (gl_gen),a
        call gl_info
        ld hl,txt_gl_head
        ld de,#0100
        ld b,32
        ld c,WHITE*16+BLUE_D
        call text6s
        ld a,(eng_minor)
        cp 26
        jr nc,.new
        ld hl,txt_gl_old
        ld de,#0A00
        ld b,32
        ld c,RED*16+NAVY
        jp text6s
.new:   call gl_list_keys
        ld hl,0
        jp gl_ask_list

gl_ret: ret

gl_info:
        ld a,(gl_play)
        or a
        ret nz                  ; (playing: row 0 stays)
        jp pg_row0

; the page closes (or another comes): the keys back, the key click as it was
gl_leave:
        ld a,(gl_play)
        or a
        ret z
        jp gl_stop_play

;------------------------------------------------------------------------------
; the engine: the request at gl_req (length A, 0: only the answer), the answer
; read (gl_reply)
gl_send:
        ld (args),a
        or a
        jr z,.go
        ld c,a
        ld b,0
        ld hl,gl_req
        ld de,args+1
        ldir
.go:    ld a,(args)
        ld c,a
        ld b,0
        inc c
        ld a,C_GAME
        call cmd
        ret c
        ret nz
        ; fall through

; the reply: u8 link, u8 busy, u8 gen, u8 0, u16 length, the answer
gl_reply:
        ld a,(reply)
        ld hl,gl_link
        cp (hl)
        jr z,.l
        ld (hl),a
        or a
        jr nz,.l1
        ld hl,txt_gl_nocable    ; no cable (or PicoAmp for Windows is not there)
        call gl_pcline
        jr .l
.l1:    ld a,#FF
        ld (gl_gen),a           ; (there again: the answer again)
.l:     ld a,(gl_link)
        or a
        ret z
        ld a,(reply+4)
        ld hl,reply+5
        or (hl)
        ret z                   ; (no answer yet)
        ld a,(reply+2)
        ld hl,gl_gen
        cp (hl)
        ret z                   ; (the one shown)
        ld (hl),a
        ld a,(reply+7)
        ld (gl_state),a
        ld hl,reply+8           ; the PC's line
        call gl_pcline
        ld a,(reply+6)
        cp GQ_LIST
        ret nz
        ; the list: after the line's 0, u16 in all, u8 here, the names
        ld hl,reply+8
        xor a
        ld bc,0
        cpir
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (gl_total),de
        ld a,(hl)
        inc hl
        cp GL_N+1
        jr c,.n
        ld a,GL_N
.n:     ld (gl_here),a
        ld de,gl_names
        or a
        jr z,.drawn
        ld b,a
.name:  push bc
        push de
        ld b,GL_W-1
.c:     ld a,(hl)
        inc hl
        or a
        jr z,.z
        ld (de),a
        inc de
        djnz .c
.skip:  ld a,(hl)               ; (too long: the rest skipped)
        inc hl
        or a
        jr nz,.skip
.z:     xor a
        ld (de),a
        pop de
        ex de,hl
        ld bc,GL_W
        add hl,bc
        ex de,hl
        pop bc
        djnz .name
.drawn: ld a,(gl_play)
        or a
        ret nz
        jp gl_draw_list

; gl_pcline: HL = text: the PC's line, row 20
gl_pcline:
        ld a,(gl_play)
        or a
        ld de,#1400
        jr z,.p
        ld de,#0C00             ; (playing: under the game's name)
.p:     ld b,32
        ld c,YELLOW*16+NAVY
        jp text6s

;------------------------------------------------------------------------------
; LIST from HL (a page)
gl_ask_list:
        ld (gl_first),hl
        ld a,GQ_LIST
        ld (gl_req),a
        ld (gl_req+1),hl
        ld a,GL_N
        ld (gl_req+3),a
        ld a,4
        jp gl_send

; the list's rows
gl_draw_list:
        ld a,(gl_total)
        ld hl,gl_total+1
        or (hl)
        jr nz,.some
        ld hl,txt_gl_none
        ld de,GL_TOP*256
        ld b,32
        ld c,GREY*16+NAVY
        call text6s
        ld b,GL_N-1
        ld d,GL_TOP+1
        jr .blank
.some:  ld ix,gl_names
        ld hl,(gl_first)
        ld (gl_i),hl
        ld d,GL_TOP
        ld b,0                  ; (entry on the page)
.row:   ld a,(gl_here)
        cp b
        jr z,.rest
        push bc
        push de
        ld hl,(gl_i)
        ld de,(gl_sel)
        or a
        sbc hl,de
        ld c,A_NORM
        jr nz,.col
        ld c,A_SEL
.col:   pop de
        push de
        push ix
        push ix
        pop hl
        ld e,0
        ld b,32
        call text6s
        pop ix
        ld bc,GL_W
        add ix,bc
        ld hl,(gl_i)
        inc hl
        ld (gl_i),hl
        pop de
        inc d
        pop bc
        inc b
        jr .row
.rest:  ld a,GL_N
        sub b
        ret z
        ld b,a
.blank: push bc
        push de
        ld hl,txt_gl_blank
        ld e,0
        ld b,32
        ld c,A_NORM
        call text6s
        pop de
        inc d
        pop bc
        djnz .blank
        ret

gl_list_keys:
        ld hl,txt_gl_keys
        ld de,#1600
        ld b,32
        ld c,GREY*16+NAVY
        call text6s
        ld hl,txt_gl_keys2
        ld de,#1700
        ld b,32
        ld c,GREY*16+NAVY
        jp text6s

;------------------------------------------------------------------------------
gl_keys:
        ld c,a
        ld a,(gl_play)
        or a
        ret nz                  ; (playing: the keys are the game's, read from the matrix)
        ld a,(eng_minor)
        cp 26
        ld a,c
        jr nc,.k
        cp 27
        jp z,fs_close
        cp 8
        jp z,fs_close
        ret
.k:     cp 27
        jp z,fs_close
        cp 8
        jp z,fs_close
        cp 13
        jp z,gl_start
        cp 30
        ld hl,-1
        jr z,gl_move
        cp 31
        ld hl,1
        jr z,gl_move
        cp 29
        ld hl,-GL_N
        jr z,gl_move
        cp 28
        ld hl,GL_N
        jr z,gl_move
        and #DF
        cp 'K'
        jp z,fs_close
        cp 'S'
        jr z,gl_stop_game
        cp 'P'
        jp z,gl_play_on
        cp 'Z'
        ret z
        cp 'G'
        ret z
        cp 'V'
        ret z
        ld a,b
        jp keys_common

; the selection HL on (within the list); another page: asked for
gl_move:
        ld de,(gl_sel)
        add hl,de
        bit 7,h
        jr z,.lo
        ld hl,0
.lo:    ld de,(gl_total)
        ld a,d
        or e
        ret z
        ex de,hl
        dec hl                  ; the last
        or a
        sbc hl,de
        add hl,de
        ex de,hl
        jr nc,.hi
        ex de,hl
.hi:    ld (gl_sel),hl
        ld a,l                  ; its page: sel & ~15
        and #F0
        ld l,a
        ld de,(gl_first)
        or a
        sbc hl,de
        add hl,de
        jp nz,gl_ask_list
        jp gl_draw_list

gl_stop_game:
        ld a,GQ_STOP
        ld (gl_req),a
        ld a,1
        jp gl_send

; Enter: START the game, then play
gl_start:
        ld a,(gl_total)
        ld hl,gl_total+1
        or (hl)
        ret z
        ld a,GQ_START
        ld (gl_req),a
        ld hl,(gl_sel)
        ld (gl_req+1),hl
        ld a,3
        call gl_send
        ; the game's name to the playing screen
        ld hl,(gl_sel)
        ld de,(gl_first)
        or a
        sbc hl,de
        ld a,l
        ld hl,gl_names
        ld de,GL_W
        or a
        jr z,.at
        ld b,a
.m:     add hl,de
        djnz .m
.at:    ld de,gl_title
        ld bc,GL_W
        ldir
        jr gl_play_now

; P: play what runs (the name from the PC's line)
gl_play_on:
        ld a,(gl_state)
        cp GS_RUNNING
        ret nz
        ld hl,txt_gl_game
        ld de,gl_title
        ld bc,txt_gl_game_n
        ldir
        ; fall through

; the playing screen; the key click off; the matrix from now on
gl_play_now:
        ld a,1
        ld (gl_play),a
        ld a,(CLIKSW)
        ld (gl_click),a
        xor a
        ld (CLIKSW),a
        ld (gl_hold),a
        ld hl,gl_sent           ; (the first input goes at once)
        ld b,GL_INPUT_N
.s:     ld (hl),#AA
        inc hl
        djnz .s
        call cls
        call setpal
        ld hl,txt_gl_playing
        ld de,#0100
        ld b,32
        ld c,WHITE*16+BLUE_D
        call text6s
        ld hl,gl_title
        ld de,#0A00
        ld b,32
        ld c,WHITE*16+NAVY
        call text6s
        ld hl,txt_gl_how1
        ld de,#1100
        ld b,32
        ld c,GREY*16+NAVY
        call text6s
        ld hl,txt_gl_how2
        ld de,#1200
        ld b,32
        ld c,GREY*16+NAVY
        call text6s
        ld hl,txt_gl_back
        ld de,#1500
        ld b,32
        ld c,CYAN*16+NAVY
        call text6s
        ld a,#FF
        ld (gl_gen),a           ; (the PC's line again)
        ret

; back to the list: every key let go on the PC, the key click again
gl_stop_play:
        xor a
        ld (gl_play),a
        ld a,(gl_click)
        ld (CLIKSW),a
        ld a,GQ_INPUT
        ld (gl_req),a
        ld hl,gl_req+1
        ld b,GL_INPUT_N
.u:     ld (hl),#FF
        inc hl
        djnz .u
        ld a,GL_INPUT_N+1
        jp gl_send

gl_back:
        call gl_stop_play
        call cls
        call setpal
        call gl_info
        ld hl,txt_gl_head
        ld de,#0100
        ld b,32
        ld c,WHITE*16+BLUE_D
        call text6s
        call gl_list_keys
        ld a,#FF
        ld (gl_gen),a
        ld hl,(gl_first)
        jp gl_ask_list

;------------------------------------------------------------------------------
; each pass: playing, the keys and the joysticks (when they changed, or again
; after a while); not playing, now and then the PC's state
gl_tick:
        ld a,(eng_minor)
        cp 26
        ret c
        ld a,(gl_play)
        or a
        jr nz,gl_scan
        ld hl,(JIFFY)
        ld de,(gl_t)
        or a
        sbc hl,de
        ld de,GL_ASK
        or a
        sbc hl,de
        ret c
        ld hl,(JIFFY)
        ld (gl_t),hl
        ld a,(gl_link)
        or a
        jr nz,.poll
        ld hl,(gl_first)        ; (no cable yet: the list again, it may come)
        jp gl_ask_list
.poll:  xor a
        jp gl_send

gl_scan:
        ld hl,gl_req+1          ; the 11 rows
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
        ; SELECT and STOP held (row 7: bits 6 and 4 low): back to the list
        ld a,(gl_req+1+7)
        and #50
        ld hl,gl_hold
        jr nz,.nohold
        inc (hl)
        ld a,(hl)
        cp GL_HOLD
        jp nc,gl_back
        jr .cmp
.nohold:
        ld (hl),0
.cmp:   ld hl,gl_req+1
        ld de,gl_sent
        ld b,GL_INPUT_N
.c:     ld a,(de)
        cp (hl)
        jr nz,.send
        inc hl
        inc de
        djnz .c
        ld hl,(JIFFY)           ; the same: again after a while (and the PC's line)
        ld de,(gl_t)
        or a
        sbc hl,de
        ld de,GL_KEEP
        or a
        sbc hl,de
        ret c
        jr .go
.send:  ld hl,0                 ; (a key: the screensaver waits)
        ld (idle_s),hl
.go:    ld hl,gl_req+1
        ld de,gl_sent
        ld bc,GL_INPUT_N
        ldir
        ld hl,(JIFFY)
        ld (gl_t),hl
        ld a,GQ_INPUT
        ld (gl_req),a
        ld a,GL_INPUT_N+1
        jp gl_send

;------------------------------------------------------------------------------
txt_gl_head:     db " GAME LINK   a game on the PC, played here",0
txt_gl_playing:  db " GAME LINK  - PLAYING",0
txt_gl_keys:     db " Enter play   P the running game   S stop",0
txt_gl_keys2:    db " Arrows choose            ESC / K back",0
txt_gl_none:     db " No games yet: see the PC's line below",0
txt_gl_blank:    db 0
txt_gl_nocable:  db "Needs the USB cable to PicoAmp for Windows",0
txt_gl_old:      db " The game link needs engine 0.26",0
txt_gl_how1:     db " The game shows on the PC; this keyboard",0
txt_gl_how2:     db " and the joystick in port A play it.",0
txt_gl_back:     db " Hold SELECT + STOP: back to the list",0
txt_gl_game:     db "The game that runs on the PC",0
txt_gl_game_n    equ $ - txt_gl_game
gl_play:         db 0
gl_link:         db 0
gl_gen:          db 0
gl_state:        db 0
gl_here:         db 0
gl_hold:         db 0
gl_click:        db 0
gl_t:            dw 0
gl_first:        dw 0
gl_sel:          dw 0
gl_total:        dw 0
gl_i:            dw 0
gl_req:          ds 16
gl_sent:         ds GL_INPUT_N
gl_title:        ds GL_W
gl_names:        ds GL_N*GL_W
mod_game_end:
