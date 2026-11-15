; ============================================================
; text.asm -- 8x8 text in SCREEN 5 (transparent, merged over the bitmap)
; ============================================================
LOAD_FONT:
        LD      HL,FONT_DATA
        LD      DE,FONT
        LD      BC,512
        LDIR
        RET

; SETFG: A = palette index for text (upper half); lower half from FGPAIR
SETFG:
        LD      (TFGL),A
        LD      B,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      (TFGH),A
        OR      B
        LD      (TFGB),A
        LD      E,B
        LD      D,0
        LD      HL,FGPAIR
        ADD     HL,DE
        LD      A,(HL)                  ; lower-half colour of the two-tone font
        LD      (TFG2L),A
        LD      B,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      (TFG2H),A
        OR      B
        LD      (TFG2B),A
        RET
; colour -> lower-half colour (white>cyan, yellow>red, cyan>blue, green>cyan, logo white>peach)
FGPAIR: DB      0,5,3,3,5,7,6,7,8,9,10,11,12,13,14,14

; PRINT: HL=string (0 terminated); TX,TY,TSC set
PRINT:
        LD      A,(HL)
        OR      A
        RET     Z
        INC     HL
        PUSH    HL
        CALL    DRAWCHAR
        LD      A,(TSC)
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      B,A
        LD      A,(TX)
        ADD     A,B
        LD      (TX),A
        POP     HL
        CALL    SONG_POLL               ; keep the tune playing while text is drawn (DI)
        JR      PRINT

; PRINT_CENTER: HL=string, TY,TSC set -> centred on x
PRINT_CENTER:
        PUSH    HL
        LD      B,0
PC1:    LD      A,(HL)
        OR      A
        JR      Z,PC2
        INC     B
        INC     HL
        JR      PC1
PC2:    LD      A,B
        ADD     A,A
        ADD     A,A
        ADD     A,A             ; *8
        LD      C,A
        LD      A,(TSC)
        CP      2
        LD      A,C
        JR      NZ,PC3
        ADD     A,A
PC3:    SRL     A
        LD      C,A
        LD      A,128
        SUB     C
        AND     $FE
        LD      (TX),A
        POP     HL
        JR      PRINT

; PRINT_SH: shadowed text. HL=string, TX,TY,TSC set, A = text colour, shadow black
PRINT_SH:
        LD      (TSTR),HL
        LD      (TCOLV),A
        LD      A,(TX)
        LD      (TXS),A
        ADD     A,2
        LD      (TX),A
        LD      A,(TY)
        INC     A
        LD      (TY),A
        XOR     A
        CALL    SETFG
        LD      HL,(TSTR)
        CALL    PRINT
        LD      A,(TXS)
        LD      (TX),A
        LD      A,(TY)
        DEC     A
        LD      (TY),A
        LD      A,(TCOLV)
        CALL    SETFG
        LD      HL,(TSTR)
        JP      PRINT

; PRINT_CENTER_SH: HL=string, TY,TSC set, A colour
PRINT_CENTER_SH:
        PUSH    AF
        CALL    PC_X            ; computes TX for centring (keeps HL)
        POP     AF
        JR      PRINT_SH
PC_X:
        PUSH    HL
        LD      B,0
PX1:    LD      A,(HL)
        OR      A
        JR      Z,PX2
        INC     B
        INC     HL
        JR      PX1
PX2:    LD      A,B
        ADD     A,A
        ADD     A,A
        ADD     A,A
        LD      C,A
        LD      A,(TSC)
        CP      2
        LD      A,C
        JR      NZ,PX3
        ADD     A,A
PX3:    SRL     A
        LD      C,A
        LD      A,128
        SUB     C
        AND     $FE
        LD      (TX),A
        POP     HL
        RET

; PRINTNUM: A = 0..99 as two digits at TX,TY
PRINTNUM:
        LD      B,'0'
PN1:    CP      10
        JR      C,PN2
        SUB     10
        INC     B
        JR      PN1
PN2:    ADD     A,'0'
        LD      HL,NUMBUF
        LD      (HL),B
        INC     HL
        LD      (HL),A
        INC     HL
        LD      (HL),0
        LD      HL,NUMBUF
        JP      PRINT

DRAWCHAR:
        LD      B,A
        LD      A,(TSC)
        CP      2
        LD      A,B
        JP      Z,DRAWCH2
        ; fall through to DRAWCH1

; ---- one 8x8 char, scale 1 ----
DRAWCH1:
        SUB     32
        CP      64
        JR      C,DC1_OK
        XOR     A
DC1_OK: LD      L,A
        LD      H,0
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        LD      DE,FONT
        ADD     HL,DE
        PUSH    HL
        POP     IX
        LD      A,(TY)
        LD      H,A
        LD      L,0
        SRL     H
        RR      L               ; HL = TY*128
        LD      A,(TX)
        SRL     A
        LD      E,A
        LD      D,0
        ADD     HL,DE
        LD      B,8
DC1_ROW:
        PUSH    BC
        PUSH    HL
        LD      A,B
        CP      5
        JR      NC,DC1_TOP
        LD      A,(TFG2H)
        LD      (CURH),A
        LD      A,(TFG2L)
        LD      (CURL),A
        JR      DC1_CS
DC1_TOP:
        LD      A,(TFGH)
        LD      (CURH),A
        LD      A,(TFGL)
        LD      (CURL),A
DC1_CS: CALL    VRD
        LD      HL,ROWBUF
        LD      B,4
        LD      C,$98
        INIR
        LD      A,(CURH)
        LD      E,A
        LD      A,(CURL)
        LD      C,A
        LD      B,(IX+0)
        INC     IX
        LD      HL,ROWBUF
        LD      D,4
DC1_BY: LD      A,(HL)
        RL      B
        JR      NC,DC1_N1
        AND     $0F
        OR      E
DC1_N1: RL      B
        JR      NC,DC1_N2
        AND     $F0
        OR      C
DC1_N2: LD      (HL),A
        INC     HL
        DEC     D
        JR      NZ,DC1_BY
        POP     HL
        PUSH    HL
        CALL    VWR
        LD      HL,ROWBUF
        LD      B,4
        LD      C,$98
        OTIR
        POP     HL
        LD      DE,128
        ADD     HL,DE
        POP     BC
        DJNZ    DC1_ROW
        RET

; ---- one 8x8 char at scale 2 (16x16) ----
DRAWCH2:
        SUB     32
        CP      64
        JR      C,DC2_OK
        XOR     A
DC2_OK: LD      L,A
        LD      H,0
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        LD      DE,FONT
        ADD     HL,DE
        PUSH    HL
        POP     IX
        LD      A,(TY)
        LD      H,A
        LD      L,0
        SRL     H
        RR      L
        LD      A,(TX)
        SRL     A
        LD      E,A
        LD      D,0
        ADD     HL,DE
        LD      B,8
DC2_ROW:
        PUSH    BC
        LD      A,B
        CP      5
        JR      NC,DC2_TOP
        LD      A,(TFG2B)
        JR      DC2_CS
DC2_TOP:
        LD      A,(TFGB)
DC2_CS: LD      (CURB),A
        LD      A,(IX+0)
        INC     IX
        LD      (GLYPH),A
        PUSH    HL
        CALL    DC2_LINE
        POP     HL
        LD      DE,128
        ADD     HL,DE
        PUSH    HL
        CALL    DC2_LINE
        POP     HL
        LD      DE,128
        ADD     HL,DE
        POP     BC
        DJNZ    DC2_ROW
        RET
DC2_LINE:
        PUSH    HL
        CALL    VRD
        LD      HL,ROWBUF
        LD      B,8
        LD      C,$98
        INIR
        LD      A,(CURB)
        LD      E,A
        LD      A,(GLYPH)
        LD      B,A
        LD      HL,ROWBUF
        LD      D,8
DL_BY:  RL      B
        JR      NC,DL_N
        LD      (HL),E
DL_N:   INC     HL
        DEC     D
        JR      NZ,DL_BY
        POP     HL
        CALL    VWR
        LD      HL,ROWBUF
        LD      B,8
        LD      C,$98
        OTIR
        RET
