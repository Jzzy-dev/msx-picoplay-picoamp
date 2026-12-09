; diag.asm - the diagnostic line of a DIAG build (sjasmplus -DDIAG -DROMBUILD)
;
; Row 0 (instead of the title) once a second, so a video of a freeze shows
; which side stops:
;
;   Z HC8 W07 C20 T03 t24 X00 L3C
;   H: engine heartbeats in the last second (about C8h; 00 = the engine's core 1 stands still)
;   W: what the engine (core 1) was doing last (PVA_W_xxx)
;   C: the last command the engine started
;   T: commands without an answer in 3 s, since the start; t: the last one's code
;   X: interrupts that were neither the frame's nor PicoAmp's own line interrupts,
;      in the last second (00 normal)
;   L: main loop rounds in the last second (about 3Ch-70h; it drops when PicoAmp hangs)
;   Z/R/-: the CPU (Z80, R800, not a turbo R)
;
; Every other second the memory line instead:
;
;   SF0A0 mEE40 HF380 EEDE2
;   S: the stack pointer when PicoAmp started, m: the lowest stack pointer seen in
;   an interrupt, H: HIMEM when PicoAmp started, E: where PicoAmp's buffers end.
;
; With an engine fault, four pages a second apart: "F<n>.1 <the text's first
; 24 letters>", .2 and .3 the rest, ".4 <the PC, 8 hex>".
; Red when something is wrong: H 00, X not 00, the stack within 64 bytes of
; the buffers, or a fault. (No plasma and no screensaver in this build: no
; room, and the line must stay in view.)

diag_init:
        ld a,(EXPTBL)
        ld hl,#002D             ; the MSX version: 3 = turbo R
        call RDSLT
        ei
        cp 3
        ld a,'-'
        jr c,.s
        ld ix,#0183             ; GETCPU: 0 Z80, 1 R800 ROM, 2 R800 DRAM
        call bios
        or a
        ld a,'Z'
        jr z,.s
        ld a,'R'
.s:     ld (dg_cpu),a
        ld hl,(#FC4A)           ; HIMEM
        ld (dg_himem),hl
        ld hl,(JIFFY)
        ld (dg_j0),hl
        ret

diag_tick:
        ld hl,(dg_loops)
        inc hl
        ld (dg_loops),hl
        ld hl,(JIFFY)
        ld de,(dg_j0)
        or a
        sbc hl,de               ; ticks since the last line
        ld a,(hold)
        ld e,a
        ld d,0
        or a
        sbc hl,de
        ret c
        add hl,de
        ex de,hl                ; DE: this second's frames
        ld hl,(JIFFY)
        ld (dg_j0),hl
        di                      ; the interrupt counts of this second
        ld hl,(dg_ints)
        ld bc,(dg_lines)
        xor a
        ld (dg_ints),a
        ld (dg_ints+1),a
        ld (dg_lines),a
        ld (dg_lines+1),a
        ei
        sbc hl,bc               ; (CF 0: xor) all but the line interrupts
        jr c,.x0
        sbc hl,de               ; and the frames: the others
        jr nc,.xp
.x0:    ld hl,0
.xp:    call sat8
        ld (dg_x),a
        ld hl,(dg_loops)
        call sat8
        ld (dg_l),a
        ld hl,0
        ld (dg_loops),hl
        ld hl,W_HB
        call rd
        ld hl,dg_hb
        ld b,(hl)
        ld (hl),a
        sub b
        ld (dg_h),a
        ld hl,W_ID+#18          ; PVA_R_WHERE
        call rd
        ld (dg_w),a
        inc hl                  ; PVA_R_LAST_CMD
        call rd
        ld (dg_c),a
        ; red when something is wrong
        ld c,WHITE*16+RED
        ld a,(dg_h)
        or a
        jr z,.col
        ld a,(dg_x)
        or a
        jr nz,.col
        ld hl,(dg_spmin)
        ld de,bss_end+64
        sbc hl,de               ; (CF 0: or a)
        jr c,.col
        ld c,A_TITLE
.col:   ld a,c
        ld (dg_col),a
        ; only on the player's own screen
        ld a,(help_on)
        ld hl,fs_on
        or (hl)
        ld hl,pg_on
        or (hl)
        ret nz
        ld de,linebuf
        ld hl,W_ID+#1A          ; PVA_R_FAULT
        call rd
        or a
        jr nz,diag_fault
        ld hl,dg_sec            ; every other second: the memory line
        inc (hl)
        bit 0,(hl)
        ld hl,dg_tab_mem
        ld bc,4*256+1           ; B entries, C 1: words
        jr nz,.tab
        ld a,(dg_cpu)
        ld (de),a
        inc de
        ld a,' '
        ld (de),a
        inc de
        ld hl,dg_tab
        ld bc,7*256+0           ; bytes
.tab:   ld a,(hl)               ; the letter
        ld (de),a
        inc de
        inc hl
        ld a,(hl)               ; the value's address
        inc hl
        push hl
        ld h,(hl)
        ld l,a
        ld a,c
        or a
        jr z,.byte
        inc hl
        ld a,(hl)
        call hx2
        dec hl
.byte:  ld a,(hl)
        call hx2
        inc de
        pop hl
        inc hl
        djnz .tab
        jr diag_put

; HL as one byte (FFh when larger)
sat8:   ld a,h
        or a
        ld a,l
        ret z
        ld a,#FF
        ret

; A as two hex digits at DE (DE after them), a space after them (DE not past it)
hx2:    push af
        rrca
        rrca
        rrca
        rrca
        call .n
        pop af
        call .n
        ld a,' '
        ld (de),a
        ret
.n:     and #0F
        add a,'0'
        cp '9'+1
        jr c,.o
        add a,'A'-'9'-1
.o:     ld (de),a
        inc de
        ret

diag_fault:                     ; A = the fault, in four pages a second apart:
        ld b,a                  ; "F<n>.1 <text 0-23>", .2 and .3 the rest of
        ld a,'F'                ; the text, ".4 <PC, 8 hex>"
        ld (de),a
        inc de
        ld a,b
        add a,'0'
        ld (de),a
        inc de
        ld a,'.'
        ld (de),a
        inc de
        ld hl,dg_sec
        inc (hl)
        ld a,(hl)
        and 3
        ld c,a
        inc a
        add a,'0'
        ld (de),a
        inc de
        ld a,' '
        ld (de),a
        inc de
        ld a,c
        cp 3
        jr nz,.text
        ld hl,W_ID+#1F          ; PVA_R_FAULT_PC, the high byte first
        ld b,4
.pc:    call rd
        call hx2
        dec hl
        djnz .pc
        jr .te
.text:  ld hl,W_ID+#F00         ; PVA_R_FAULT_TEXT + page * 24
        or a
        jr z,.t0
        ld b,a
.pg:    push bc
        ld bc,24
        add hl,bc
        pop bc
        djnz .pg
.t0:    ld b,24
.tx:    call rd
        cp ' '
        jr c,.te
        ld (de),a
        inc de
        inc hl
        djnz .tx
.te:    ld a,WHITE*16+RED
        ld (dg_col),a
diag_put:
        xor a
        ld (de),a
        ld hl,linebuf
        ld de,#0001
        ld b,29
        ld a,(dg_col)
        ld c,a
        jp put_str

; a command without an answer (from cmd)
diag_timeout:
        ld a,(code)
        ld (dg_tocode),a
        ld a,(dg_to)
        inc a
        ret z                   ; (stays at FFh)
        ld (dg_to),a
        ret

; the lines: a letter and the value's address
dg_tab:         db 'H'
                dw dg_h
                db 'W'
                dw dg_w
                db 'C'
                dw dg_c
                db 'T'
                dw dg_to
                db 't'
                dw dg_tocode
                db 'X'
                dw dg_x
                db 'L'
                dw dg_l
dg_tab_mem:     db 'S'
                dw rom_sp
                db 'm'
                dw dg_spmin
                db 'H'
                dw dg_himem
                db 'E'
                dw dg_end

dg_end:         dw bss_end
dg_cpu:         db '-'
dg_hb:          db 0
dg_h:           db 0
dg_w:           db 0
dg_c:           db 0
dg_x:           db 0
dg_l:           db 0
dg_to:          db 0
dg_tocode:      db 0
dg_col:         db 0
dg_sec:         db 0
dg_j0:          dw 0
dg_loops:       dw 0
dg_ints:        dw 0
dg_lines:       dw 0
dg_himem:       dw 0
dg_spmin:       dw #FFFF
