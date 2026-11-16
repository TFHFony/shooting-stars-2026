; ============================================================
; unpack.asm -- ZX0 unpacker (Einar Saukas' format v2; decoder after his standard Z80 decoder, with the first bit of
; the length codes inline and a hook after every token for the tune). Elias-gamma: stop flag 1, data bits inverted.
; Each image is stored as 4 chunks of 53 rows (6784 bytes). A chunk is unpacked into the RAM buffer DECBUF and then
; sent to VRAM with OTIR, which is ~10x faster than copying matches inside VRAM.
; In : HL = packed data (ROM, page 2), DE = destination in RAM, IY = ZX_L1 (no tune) or ZX_POLL (tune playing)
; ============================================================

        MACRO RDBIT
        ADD     A,A
        CALL    Z,ZX_REFILL
        ENDM

UNPACK:
        LD      IY,(UP_IYV)
        LD      BC,$FFFF
        PUSH    BC                      ; last offset = -1 (offset 1)
        INC     BC                      ; BC = 0
        LD      A,$80                   ; bit buffer
ZX_LIT: JP      (IY)                    ; after every token: ZX_L1, or ZX_POLL (the tune keeps playing)
ZX_L1:  INC     C                       ; literals: interlaced Elias-gamma length, first bit inline
        ADD     A,A
        JR      NZ,ZX_L2
        LD      A,(HL)
        INC     HL
        RLA
ZX_L2:  CALL    NC,ZX_BT
        LDIR                            ; copy the literals
        ADD     A,A                     ; copy from the last offset, or a new offset?
        JR      C,ZX_NEW
        INC     C                       ; length of the copy
        ADD     A,A
        JR      NZ,ZX_L3
        LD      A,(HL)
        INC     HL
        RLA
ZX_L3:  CALL    NC,ZX_BT
ZX_COPY:
        EX      (SP),HL                 ; HL = offset, source on the stack
        PUSH    HL
        ADD     HL,DE                   ; destination - offset
        LDIR
        POP     HL
        EX      (SP),HL                 ; offset on the stack, HL = source
        ADD     A,A                     ; literals or a new offset?
        JR      NC,ZX_LIT
ZX_NEW: CALL    ZX_ELIAS                ; offset MSB
        EX      AF,AF'
        POP     AF                      ; discard the last offset
        XOR     A
        SUB     C
        RET     Z                       ; end marker
        LD      B,A
        EX      AF,AF'
        LD      C,(HL)                  ; offset LSB
        INC     HL
        RR      B                       ; the last offset bit is the first bit of the length
        RR      C
        PUSH    BC                      ; the new offset
        LD      BC,1
        CALL    NC,ZX_BT
        INC     BC
        JR      ZX_COPY
ZX_ELIAS:
        INC     C
ZX_LOOP:
        RDBIT                           ; stop flag: 1 = the code ends
        RET     C
ZX_BT:  RDBIT                           ; data bit (stored inverted)
        CCF
        RL      C
        RL      B
        JR      ZX_LOOP
ZX_REFILL:                              ; bit buffer empty (the sentinel was shifted out): next byte
        LD      A,(HL)
        INC     HL
        RLA
        RET
; tune keeps playing while a picture is unpacked: all of this runs in DI, so the VDP frame flag is polled
ZX_POLL:
        CALL    SONG_POLL
        JP      ZX_L1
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
        LD      HL,ZX_L1
        LD      A,(SONGON)
        OR      A
        JR      Z,LI0
        LD      HL,ZX_POLL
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
