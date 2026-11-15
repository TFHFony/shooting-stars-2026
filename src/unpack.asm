; ============================================================
; unpack.asm -- Pletter 0.5c unpacker (XL2S original structure, LDIR based)
; Each image is stored as 4 chunks of 53 rows (6784 bytes). A chunk is
; unpacked into the RAM buffer DECBUF and then sent to VRAM with OTIR,
; which is ~10x faster than copying matches inside VRAM.
; In : HL = packed data (ROM, page 2), DE = destination in RAM
; ============================================================
        MACRO GETBIT
        ADD     A,A
        CALL    Z,UP_GETBIT
        ENDM
        MACRO GETBITEXX
        ADD     A,A
        CALL    Z,UP_GETBITEXX
        ENDM

UNPACK:
        LD      A,(HL)
        INC     HL
        EXX
        LD      DE,0
        ADD     A,A
        INC     A
        RL      E
        ADD     A,A
        RL      E
        ADD     A,A
        RL      E
        RL      E
        LD      HL,UP_MODES
        ADD     HL,DE
        LD      E,(HL)
        LD      IXL,E
        INC     HL
        LD      E,(HL)
        LD      IXH,E
        LD      E,1
        EXX
        LD      IY,(UP_IYV)
UP_LIT:
        LDI
UP_LOOP:
        GETBIT
        JR      NC,UP_LIT
        EXX
        LD      H,D
        LD      L,E
UP_GETLEN:
        GETBITEXX
        JR      NC,UP_LENOK
UP_LUS:
        GETBITEXX
        ADC     HL,HL
        JR      C,UP_END
        GETBITEXX
        JR      NC,UP_LENOK
        GETBITEXX
        ADC     HL,HL
        JR      C,UP_END
        GETBITEXX
        JP      C,UP_LUS
UP_LENOK:
        INC     HL
        EXX
        LD      C,(HL)
        INC     HL
        LD      B,0
        BIT     7,C
        JP      Z,UP_OFFS
        JP      (IX)

UP_MODE6:
        GETBIT
        RL      B
UP_MODE5:
        GETBIT
        RL      B
UP_MODE4:
        GETBIT
        RL      B
UP_MODE3:
        GETBIT
        RL      B
UP_MODE2:
        GETBIT
        RL      B
        GETBIT
        JR      NC,UP_OFFS
        OR      A
        INC     B
        RES     7,C
UP_OFFS:
        INC     BC
        PUSH    HL
        EXX
        PUSH    HL
        EXX
        LD      L,E
        LD      H,D
        SCF
        CCF                             ; clear carry (keeps the bit buffer in A)
        SBC     HL,BC
        POP     BC
        LDIR
        POP     HL
        JP      (IY)

UP_END:
        EXX
        RET
; tune keeps playing while a picture is unpacked: all of this runs in DI, so the VDP frame flag is polled
UP_POLL:
        CALL    SONG_POLL
        JP      UP_LOOP
; SONG_POLL: if the frame flag is set, run one tick of the tune. Keeps every register.
SONG_POLL:
        PUSH    AF
        LD      A,(SONGON)
        OR      A
        JR      NZ,SPL0
        POP     AF                      ; no tune: leave the frame flag alone
        RET
SPL0:   IN      A,($99)
        RLA
        JR      C,SPL1
        POP     AF
        RET
SPL1:   PUSH    BC
        PUSH    DE
        PUSH    HL
        PUSH    IX
        PUSH    IY
        CALL    SONG_UPDATE
        POP     IY
        POP     IX
        POP     HL
        POP     DE
        POP     BC
        POP     AF
        RET
UP_GETBIT:
        LD      A,(HL)
        INC     HL
        RLA
        RET
UP_GETBITEXX:
        EXX
        LD      A,(HL)
        INC     HL
        EXX
        RLA
        RET

UP_MODES:
        DW      UP_OFFS,UP_MODE2,UP_MODE3,UP_MODE4,UP_MODE5,UP_MODE6

; LOADIMG: A = image index -> decoded into VRAM. Table per image: nchunks, bytes/chunk, then
; per chunk: bank, packed source, VRAM destination.
LOADIMG:
        ADD     A,A
        LD      L,A
        LD      H,0
        LD      DE,IMGTAB
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        EX      DE,HL                   ; HL = chunk table of this image
        LD      A,(HL)
        INC     HL
        LD      (IMG_N),A
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (IMG_LEN),DE
        PUSH    HL
        LD      HL,UP_LOOP
        LD      A,(SONGON)
        OR      A
        JR      Z,LI0
        LD      HL,UP_POLL
LI0:    LD      (UP_IYV),HL
        POP     HL
        LD      A,(IMG_N)
        LD      B,A
LI1:    PUSH    BC
        LD      A,(HL)
        INC     HL
        LD      (BANK2),A
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      B,(HL)
        INC     HL
        PUSH    HL                      ; next table entry
        PUSH    BC                      ; vram destination
        EX      DE,HL                   ; HL = packed source
        LD      DE,DECBUF
        CALL    UNPACK
        POP     HL                      ; HL = vram destination
        CALL    VWR
        LD      HL,DECBUF
        LD      A,(IMG_LEN+1)
        LD      D,A
        LD      C,$98
        OR      A
        JR      Z,LI3
LI2:    CALL    SONG_POLL
        LD      B,0
        OTIR
        DEC     D
        JR      NZ,LI2
LI3:    LD      A,(IMG_LEN)
        OR      A
        JR      Z,LI4
        LD      B,A
        OTIR
LI4:    POP     HL
        POP     BC
        DJNZ    LI1
        RET
IMGTAB: DW      GFX_SCREEN51,GFX_SCREEN52,GFX_SCREEN53,GFX_SCREEN54,GFX_SHSTARS,GFX_VICTORY,GFX_FONYLOGO,GFX_PRESENTS
