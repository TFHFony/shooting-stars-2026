; ============================================================
; hs.asm -- score and high-score table, the part in the code bank (the screens are in hsmod.asm, ROM bank 2)
; ============================================================
; HS_INIT: default table (best first)
HS_INIT:
        LD      HL,HS_DEF
        LD      DE,HSTAB
        LD      BC,25
        LDIR
        LD      A,$FF
        LD      (HSPOS),A
        RET
HS_DEF: DB      "TFH",10000 & 255,10000 >> 8
        DB      "JOM",7500 & 255,7500 >> 8
        DB      "M83",5000 & 255,5000 >> 8
        DB      "GPS",2500 & 255,2500 >> 8
        DB      "BBS",1250 & 255,1250 >> 8

; NEWGAME: score 0, 3 lives
NEWGAME:
        LD      HL,0
        LD      (SCORE),HL
        LD      A,3
        LD      (LIVES),A
        RET

; HSM_CALL: HL = entry point in the module (ROM bank 2 in page 2); the images' bank 1 is back in page 2 afterwards
HSM_CALL:
        LD      A,HSM_BANK
        JR      HSM_GO
HSB_CALL:                               ; the time bonus screen is in the tail of ROM bank 3
        LD      A,HSB_BANK
HSM_GO: LD      (BANK2),A
        LD      DE,HSM_BACK
        PUSH    DE
        JP      (HL)
HSM_BACK:
        LD      A,1
        LD      (BANK2),A
        RET

; ---- helpers (the screens in hsmod.asm use them too) ----
; HM_NUMS: HL -> 5 characters at DE (leading zeros as spaces) + 0
HM_NUMS:
        PUSH    DE
        LD      BC,-10000
        CALL    HM_D
        LD      BC,-1000
        CALL    HM_D
        LD      BC,-100
        CALL    HM_D
        LD      BC,-10
        CALL    HM_D
        LD      BC,-1
        CALL    HM_D
        XOR     A
        LD      (DE),A
        POP     HL
        LD      B,4
HN1:    LD      A,(HL)
        CP      '0'
        RET     NZ
        LD      (HL),' '
        INC     HL
        DJNZ    HN1
        RET
HM_D:   LD      A,'0'-1
HD1:    INC     A
        ADD     HL,BC
        JR      C,HD1
        SBC     HL,BC
        LD      (DE),A
        INC     DE
        RET

HM_PTR:                                 ; A = row -> HL = HSTAB + 5 * A
        LD      L,A
        LD      H,0
        LD      D,H
        LD      E,L
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,DE
        LD      DE,HSTAB
        ADD     HL,DE
        RET

; HM_LINE: HL = text, A = colour, B = TY, C = TSC -> centred with shadow
HM_LINE:
        LD      D,A
        LD      A,B
        LD      (TY),A
        LD      A,C
        LD      (TSC),A
        LD      A,D
        JP      PRINT_CENTER_SH

; HM_TXTS: HL = table of lines: y (0 ends), scale, colour, text address
HM_TXTS:
        LD      A,(HL)
        OR      A
        RET     Z
        LD      B,A
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      A,(HL)
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        PUSH    HL
        EX      DE,HL
        CALL    HM_LINE
        POP     HL
        JR      HM_TXTS

; HM_NUMLINE: B = y, HL = number: the field (x 88, 80 wide, 18 high) is cleared and the number printed in it, scale 2
HM_NUMLINE:
        PUSH    BC
        LD      DE,LINEBUF
        CALL    HM_NUMS
        POP     BC
        PUSH    BC
        LD      C,B
        LD      B,88
        LD      D,80
        LD      E,18
        XOR     A
        CALL    FILLR
        POP     BC
        LD      HL,LINEBUF
HNL1:   LD      A,(HL)                  ; centre the digits: skip the leading spaces
        CP      ' '
        JR      NZ,HNL2
        INC     HL
        JR      HNL1
HNL2:   LD      A,5
        LD      C,2
        JP      HM_LINE

; time bonus screen texts
HM_BT:  DB      54,2,2
        DW      HM_T1
        DB      84,1,1
        DW      HM_T2
        DB      126,1,1
        DW      HM_T3
        DB      168,1,1
        DW      HM_T4
        DB      0
HM_T1:  DB      "TIME BONUS",0
HM_T2:  DB      "SECONDS LEFT",0
HM_T3:  DB      "POINTS PER SECOND",0
HM_T4:  DB      "SCORE",0
