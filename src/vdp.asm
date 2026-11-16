; ============================================================
; vdp.asm -- VDP helpers (all called with interrupts disabled)
; ============================================================
; VWR: HL = VRAM address (0..$7FFF) -> set write pointer (sets R#14). Keeps HL.
VWR:
        LD      A,H
        RLCA
        RLCA
        AND     3
        OUT     ($99),A
        LD      A,$8E
        OUT     ($99),A
        LD      A,L
        OUT     ($99),A
        LD      A,H
        AND     $3F
        OR      $40
        OUT     ($99),A
        RET
VRD:
        LD      A,H
        RLCA
        RLCA
        AND     3
        OUT     ($99),A
        LD      A,$8E
        OUT     ($99),A
        LD      A,L
        OUT     ($99),A
        LD      A,H
        AND     $3F
        OUT     ($99),A
        RET
VWR_DE:
        EX      DE,HL
        CALL    VWR
        EX      DE,HL
        RET

; wait for VDP command engine to finish
; The wait loop is the interrupt window of the game: the tune is played by the H.TIMI hook (see KEYI_HOOK /
; TIMI_HOOK), and a command can take longer than a frame. R15SH tells KEYI_HOOK that R#15 has to be put back to 0
; before the BIOS reads status register 0; the loop sets R#15 = 2 again after every window.
WAIT_CE:
        LD      A,2
        LD      (R15SH),A
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A
WCE1:   EI
        IN      A,($99)                 ; an interrupt is taken after this instruction, before the DI
        DI
        RRA
        JR      NC,WCE2
        LD      A,2
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A
        JR      WCE1
WCE2:   XOR     A
        LD      (R15SH),A
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A
        RET

; FILL: FX,FY,FW(0=256),FH,FC -> HMMV rectangle on page 0
FILL:
        CALL    WAIT_CE
        LD      A,36
        OUT     ($99),A
        LD      A,$91
        OUT     ($99),A
        LD      C,$9B
        LD      A,(FX)
        OUT     (C),A
        XOR     A
        OUT     (C),A
        LD      A,(FY)
        OUT     (C),A
        XOR     A
        OUT     (C),A
        LD      A,(FW)
        OUT     (C),A
        LD      A,(FW)
        OR      A
        LD      A,0
        JR      NZ,FL1
        INC     A
FL1:    OUT     (C),A
        LD      A,(FH)
        OUT     (C),A
        XOR     A
        OUT     (C),A
        LD      A,(FC)
        LD      B,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        OR      B
        OUT     (C),A
        XOR     A
        OUT     (C),A
        LD      A,$C0
        OUT     (C),A
        JP      WAIT_CE

; FILLR: B=x C=y D=w E=h A=colour
FILLR:
        LD      (FC),A
        LD      A,B
        LD      (FX),A
        LD      A,C
        LD      (FY),A
        LD      A,D
        LD      (FW),A
        LD      A,E
        LD      (FH),A
        JR      FILL

CLS_BLACK:
        XOR     A
        LD      (FX),A
        LD      (FY),A
        LD      (FW),A
        LD      (FC),A
        LD      A,212
        LD      (FH),A
        JR      FILL

; VDPW: B = value, C = register (own routine: the BIOS WRTVDP re-enables interrupts)
VDPW:
        LD      A,B
        OUT     ($99),A
        LD      A,C
        OR      $80
        OUT     ($99),A
        RET
DISP_OFF:
        LD      A,(R1VAL)
        AND     $BF
        LD      (R1VAL),A
        LD      B,A
        LD      C,1
        JR      VDPW
DISP_ON:
        LD      A,(R1VAL)
        OR      $40
        LD      (R1VAL),A
        LD      B,A
        LD      C,1
        JR      VDPW

; palette: SETPAL0 resets the palette pointer, SETPAL writes B bytes from HL
SETPAL0:
        XOR     A
        OUT     ($99),A
        LD      A,$90
        OUT     ($99),A
        RET
SETPAL:
        LD      C,$9A
        OTIR
        RET

; game palette: fixed 0..8 + hue row (A = hue)
SETPAL_GAME:
        PUSH    AF
        CALL    SETPAL0
        LD      HL,PAL_FIXED
        LD      B,18
        CALL    SETPAL
        POP     AF
        LD      L,A
        LD      H,0
        ADD     HL,HL           ; *2
        LD      D,H
        LD      E,L
        ADD     HL,HL           ; *4
        ADD     HL,HL           ; *8
        ADD     HL,DE           ; *10
        ADD     HL,DE           ; *12
        ADD     HL,DE           ; *14
        LD      DE,PAL_HUES
        ADD     HL,DE
        LD      B,14
        JP      SETPAL
SETPAL_LOGO:
        CALL    SETPAL0
        LD      HL,PAL_LOGO
        LD      B,32
        JP      SETPAL

; border colour: A = palette index
SET_BORDER:
        OUT     ($99),A
        LD      A,$87
        OUT     ($99),A
        RET

; sprite shadow -> VRAM
SPR_UPDATE:
        LD      HL,SPR_ATT
        CALL    VWR
        LD      HL,SPRSH
        LD      B,64
        LD      C,$98
        OTIR
        RET

SPR_HIDE_ALL:                   ; every sprite hidden (216 ends the list at sprite 0)
        LD      HL,SPRSH
        LD      B,16
SH1:    LD      (HL),216
        INC     HL
        XOR     A
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        DJNZ    SH1
        JP      SPR_UPDATE

; SETSPRCOL: A=sprite number, B=shape(0 star,1 bomb), C=colour index (COLTAB)
SETSPRCOL:
        LD      (TMPK),A
        LD      HL,COLTAB
        LD      E,C
        LD      D,0
        ADD     HL,DE
        LD      D,(HL)          ; D = palette colour
        LD      HL,BUF
        LD      A,B
        OR      A
        JR      NZ,SSC_BOMB
        LD      B,16
SSC1:   LD      (HL),D
        INC     HL
        DJNZ    SSC1
        JR      SSC_W
SSC_BOMB:
        LD      B,5
SSC2:   LD      (HL),2          ; fuse spark: yellow
        INC     HL
        DJNZ    SSC2
        LD      B,11
SSC3:   LD      (HL),D
        INC     HL
        DJNZ    SSC3
SSC_W:
        LD      A,(UDON)
        OR      A
        LD      HL,BUF
        CALL    NZ,REV16                ; upside down: colour table lines in reverse order
        LD      A,(TMPK)
        LD      L,A
        LD      H,0
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        LD      DE,SPR_COL
        ADD     HL,DE
        CALL    VWR
        LD      HL,BUF
        LD      B,16
        LD      C,$98
        OTIR
        RET
COLTAB: DB      2,5,4,3,1       ; yellow, cyan, green, red, white (star core)

; cart colour tables (sprite 0 = rim+wheels, sprite 1 = body)
SETUP_CART_COLS:
        LD      HL,CART_COL0
        LD      DE,BUF
        LD      BC,32
        LDIR
        LD      A,(UDON)
        OR      A
        JR      Z,SCC0
        LD      HL,BUF
        CALL    REV16
        LD      HL,BUF+16
        CALL    REV16
SCC0:   LD      A,(REVF)
        OR      A
        JR      Z,SCC1
        LD      HL,BUF                  ; reversed controls: the yellow parts of the cart turn red
        LD      B,32
SCC3:   LD      A,(HL)
        CP      2
        JR      NZ,SCC4
        LD      (HL),3
SCC4:   INC     HL
        DJNZ    SCC3
SCC1:   LD      HL,SPR_COL
        CALL    VWR
        LD      HL,BUF
        LD      B,32
        LD      C,$98
        OTIR
        RET
; REV16: reverse the 16 bytes at HL in place
REV16:
        LD      D,H
        LD      E,L
        LD      BC,15
        EX      DE,HL
        ADD     HL,BC
        EX      DE,HL                   ; DE = last byte
        LD      B,8
RV1:    LD      A,(DE)
        LD      C,(HL)
        LD      (HL),A
        LD      A,C
        LD      (DE),A
        INC     HL
        DEC     DE
        DJNZ    RV1
        RET

; sprite patterns, every 16 bytes in reverse order = every 16x16 pattern turned upside down
SPR_PATTERNS_FLIP:
        LD      HL,SPR_PAT
        CALL    VWR
        LD      HL,SPRITE_PATS
        LD      C,(SPRITE_PATS_END-SPRITE_PATS)/16
SPF0:   PUSH    HL
        LD      DE,15
        ADD     HL,DE
        LD      B,16
SPF1:   LD      A,(HL)
        OUT     ($98),A
        DEC     HL
        DJNZ    SPF1
        POP     HL
        LD      DE,16
        ADD     HL,DE
        DEC     C
        JR      NZ,SPF0
        RET

; FLIP_SCREEN: the picture on page 0 (212 lines) turned upside down, via page 1 (VDP HMMM copies)
FLIP_SCREEN:
        LD      D,0
FLP1:    CALL    WAIT_CE
        LD      A,32
        OUT     ($99),A
        LD      A,$91
        OUT     ($99),A
        LD      C,$9B
        XOR     A
        OUT     (C),A
        OUT     (C),A                   ; source x = 0
        OUT     (C),D                   ; source y = D
        XOR     A
        OUT     (C),A
        OUT     (C),A
        OUT     (C),A                   ; destination x = 0
        LD      A,211
        SUB     D
        OUT     (C),A                   ; destination y = 211-D on page 1
        LD      A,1
        OUT     (C),A
        XOR     A
        OUT     (C),A
        LD      A,1
        OUT     (C),A                   ; 256 pixels
        OUT     (C),A                   ; 1 line
        XOR     A
        OUT     (C),A
        OUT     (C),A
        OUT     (C),A
        LD      A,$D0
        OUT     (C),A                   ; HMMM
        CALL    SONG_POLL
        INC     D
        LD      A,D
        CP      212
        JR      NZ,FLP1
        CALL    WAIT_CE
        LD      A,32
        OUT     ($99),A
        LD      A,$91
        OUT     ($99),A
        LD      C,$9B
        XOR     A
        OUT     (C),A
        OUT     (C),A                   ; source x
        OUT     (C),A
        LD      A,1
        OUT     (C),A                   ; source y = 256
        XOR     A
        OUT     (C),A
        OUT     (C),A                   ; destination 0,0
        OUT     (C),A
        OUT     (C),A
        OUT     (C),A
        LD      A,1
        OUT     (C),A                   ; 256 pixels
        LD      A,212
        OUT     (C),A
        XOR     A
        OUT     (C),A                   ; 212 lines
        OUT     (C),A
        OUT     (C),A
        LD      A,$D0
        OUT     (C),A
        JP      WAIT_CE
CART_COL0:
        DB      0,0,0,1,5,5,0,0,0,0,0,2,2,3,0,0
CART_COL1:
        DB      0,0,0,0,0,0,1,5,5,7,7,0,0,0,0,0

; sprite patterns -> VRAM
SPR_PATTERNS:
        LD      HL,SPR_PAT
        CALL    VWR
        LD      HL,SPRITE_PATS
        LD      BC,SPRITE_PATS_END-SPRITE_PATS
SP1:    LD      A,(HL)
        OUT     ($98),A
        INC     HL
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,SP1
        RET

; PSG write A=reg E=value
PSGW:
        OUT     ($A0),A
        LD      A,E
        OUT     ($A1),A
        RET

; ---- fade in from black (levels) ----
PALBUF  EQU $C470               ; 32 bytes: the target palette of the level
; FADE_BUILD: builds the level palette (as SETPAL_GAME would write it) in PALBUF
FADE_BUILD:
        LD      HL,PAL_FIXED
        LD      DE,PALBUF
        LD      BC,18
        LDIR
        LD      A,(LV_HUE)
        LD      L,A
        LD      H,0
        ADD     HL,HL
        LD      D,H
        LD      E,L
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,DE
        ADD     HL,DE
        ADD     HL,DE
        LD      DE,PAL_HUES
        ADD     HL,DE
        LD      DE,PALBUF+18
        LD      BC,14
        LDIR
        RET
; SCALE3: A = c (0..7), D = level (0..8) -> A = c*D/8
SCALE3:
        OR      A
        RET     Z
        PUSH    BC
        LD      B,A
        XOR     A
SC3L:   ADD     A,D
        DJNZ    SC3L
        POP     BC
        SRL     A
        SRL     A
        SRL     A
        RET
; FADE_SET: writes PALBUF scaled to D/8 into the palette
FADE_SET:
        CALL    SETPAL0
        LD      HL,PALBUF
        LD      E,16
FS_L:   LD      A,(HL)
        INC     HL
        PUSH    AF
        RRCA
        RRCA
        RRCA
        RRCA
        AND     7
        CALL    SCALE3
        ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      C,A
        POP     AF
        AND     7
        CALL    SCALE3
        OR      C
        OUT     ($9A),A
        LD      A,(HL)
        INC     HL
        AND     7
        CALL    SCALE3
        OUT     ($9A),A
        DEC     E
        JR      NZ,FS_L
        RET
; FADE_IN: levels 1..8, 3 frames each (the screen is already on, palette black)
FADE_IN:
        LD      D,1
FI_L:   PUSH    DE
        CALL    WAITVB
        POP     DE
        PUSH    DE
        CALL    FADE_SET
        POP     DE
        LD      B,2
FI_W:   PUSH    BC
        PUSH    DE
        CALL    WAITVB
        POP     DE
        POP     BC
        DJNZ    FI_W
        INC     D
        LD      A,D
        CP      9
        JR      C,FI_L
        RET
