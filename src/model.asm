; ============================================================
; model.asm -- the picture that shows on the title screen when "D" is pressed (generated data: model.inc)
; SCREEN 5, a dithered picture of 88x68 pixels at normal size below a line of text. The tune keeps playing. Any key goes
; back to the title.
; The picture is packed (ZX0) in a few pieces that fill the gaps of the data banks; every piece is a whole number
; of picture rows, unpacked into DECBUF and sent to VRAM row by row (the rows are centred on the screen).
; ============================================================
MODEL_SHOW:
        DI
        CALL    DISP_OFF
        CALL    SETPAL0
        LD      HL,MODEL_PAL
        LD      B,32
        CALL    SETPAL
        LD      HL,0
        CALL    VWR
        LD      D,212/2                 ; whole page black (colour 0): 106 blocks of 256 bytes, the tune is polled in between
MDL0:   CALL    SONG_POLL
        XOR     A
        LD      B,A
MDL0A:  OUT     ($98),A
        DJNZ    MDL0A
        DEC     D
        JR      NZ,MDL0
        LD      HL,MODEL_TXT            ; the line of text is stored scrambled
        LD      DE,DECBUF
        LD      B,MODEL_TXT_LEN
        LD      C,MODEL_KEY
MDL1:   LD      A,(HL)
        XOR     C
        LD      (DE),A
        INC     HL
        INC     DE
        LD      A,C
        ADD     A,MODEL_STEP
        LD      C,A
        DJNZ    MDL1
        XOR     A
        LD      (DE),A
        LD      A,2
        LD      (TSC),A
        LD      A,MODEL_TY
        LD      (TY),A
        LD      A,15
        CALL    SETFG                   ; white (lower half of the letters: colour 14)
        LD      HL,DECBUF
        CALL    PRINT_CENTER
        LD      HL,ZX_L1
        LD      A,(SONGON)
        OR      A
        JR      Z,MDL2
        LD      HL,ZX_POLL
MDL2:   LD      (UP_IYV),HL
        LD      HL,MODEL_TAB
        LD      B,(HL)                  ; number of pieces
        INC     HL
MDL3:   PUSH    BC
        LD      A,(HL)
        INC     HL
        LD      (BANK2),A
        LD      E,(HL)
        INC     HL
        LD      D,(HL)                  ; DE = packed source
        INC     HL
        LD      A,(HL)                  ; source rows
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      B,(HL)                  ; BC = VRAM destination
        INC     HL
        PUSH    HL                      ; next table entry
        PUSH    AF
        PUSH    BC
        EX      DE,HL
        LD      DE,DECBUF
        CALL    UNPACK
        POP     DE                      ; DE = VRAM address of the first row
        POP     AF
        LD      (UP_N),A
        LD      HL,DECBUF
MDL4:   CALL    SONG_POLL
        PUSH    DE
        EX      DE,HL
        CALL    VWR                     ; row address
        EX      DE,HL                   ; HL = source row again
        LD      BC,MODEL_RB*256+$98
        OTIR
        POP     DE
        EX      DE,HL
        LD      BC,128
        ADD     HL,BC                   ; next screen row
        EX      DE,HL
        LD      A,(UP_N)
        DEC     A
        LD      (UP_N),A
        JR      NZ,MDL4
        POP     HL
        POP     BC
        DJNZ    MDL3
        CALL    DISP_ON
MDL6:   CALL    WAITVB                  ; wait until all keys are up, then for a key, then until it is up again
        CALL    MDL_ANYKEY
        JR      NZ,MDL6
MDL7:   CALL    WAITVB
        CALL    MDL_ANYKEY
        JR      Z,MDL7
MDL8:   CALL    WAITVB
        CALL    MDL_ANYKEY
        JR      NZ,MDL8
        RET
; MDL_ANYKEY: NZ when any key of the matrix or a joystick button is down
MDL_ANYKEY: LD      C,8
        LD      D,$FF
MDLK1:    LD      A,C
        PUSH    BC
        PUSH    DE
        CALL    SNSMAT
        POP     DE
        POP     BC
        AND     D
        LD      D,A
        DEC     C
        JP      P,MDLK1
        LD      A,D
        CPL
        PUSH    AF
        CALL    READ_FIRE
        POP     BC
        OR      B
        DI
        RET
        INCLUDE "model.inc"
