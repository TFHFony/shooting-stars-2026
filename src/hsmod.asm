; ============================================================
; hsmod.asm -- high-score module: the table screen and the name entry.
; Part of the code bank (included by main.asm); the helpers are in hs.asm.
; ============================================================

; ---- the high-score table; C = 1: with "PRESS FIRE"; the row HSPOS is shown in the other colour ----
HM_SHOW:
        PUSH    BC
        CALL    STORY_HEAD
        LD      HL,HM_T5
        LD      A,2
        LD      B,52
        LD      C,2
        CALL    HM_LINE
        LD      A,84
        LD      (TY),A
        LD      B,0
HS1:    PUSH    BC
        LD      A,B
        CALL    HM_PTR
        LD      DE,LINEBUF
        LD      A,B
        ADD     A,'1'
        LD      (DE),A
        INC     DE
        LD      A,' '
        LD      (DE),A
        INC     DE
        LD      BC,3
        LDIR                            ; the name
        LD      A,' '
        LD      (DE),A
        INC     DE
        LD      A,(HL)
        INC     HL
        LD      H,(HL)
        LD      L,A
        CALL    HM_NUMS
        POP     BC
        PUSH    BC
        LD      A,(HSPOS)
        CP      B
        LD      A,5
        JR      NZ,HS2
        LD      A,2
HS2:    LD      HL,LINEBUF
        CALL    PRINT_CENTER_SH
        LD      A,(TY)
        ADD     A,22
        LD      (TY),A
        POP     BC
        INC     B
        LD      A,B
        CP      5
        JR      C,HS1
        POP     BC
        LD      A,C
        OR      A
        JR      Z,HS3
        LD      HL,HM_T6
        LD      A,1
        LD      B,200
        LD      C,1
        CALL    HM_LINE
HS3:    LD      HL,HM_POS
        JP      ST_SPRITES

; ---- the game is won: final score, stars dancing on small circles ----
HM_WIN:
        CALL    STORY_HEAD
        LD      HL,HM_WT
        CALL    HM_TXTS
        LD      HL,(SCORE)
        LD      B,112
        CALL    HM_NUMLINE
        LD      HL,HM_T6
        LD      A,1
        LD      B,200
        LD      C,1
        CALL    HM_LINE
        LD      HL,HM_WPOS
        CALL    ST_SPRITES
        JP      WAIT_FIRE

HM_WT:  DB      56,2,2
        DW      HM_W1
        DB      94,1,1
        DW      HM_W2
        DB      152,1,5
        DW      HM_W3
        DB      0
HM_W1:  DB      "VICTORY!",0
HM_W2:  DB      "FINAL SCORE",0
HM_W3:  DB      "THANKS FOR PLAYING",0
; sprite positions (y, x): 4 stars beside the text, the 4 bombs stay out of sight
HM_WPOS: DB     62,14, 62,226, 112,6, 112,234
         DB     224,0, 224,0, 224,0, 224,0

; ---- game over / game won: does the score make the table? Insert, ask the name, show the table ----
HM_END:
        LD      HL,(SCORE)
        LD      A,H
        OR      L
        RET     Z
        LD      B,0
        LD      IX,HSTAB
HE1:    LD      E,(IX+3)
        LD      D,(IX+4)
        LD      HL,(SCORE)
        OR      A
        SBC     HL,DE
        JR      C,HE2
        JR      NZ,HE3                  ; score > entry: found
HE2:    LD      DE,5
        ADD     IX,DE
        INC     B
        LD      A,B
        CP      5
        JR      C,HE1
        RET                             ; not in the top 5
HE3:    LD      A,B
        LD      (HSPOS),A
        LD      C,A
        LD      A,4
        SUB     C
        JR      Z,HE4
        LD      C,A
        ADD     A,A
        ADD     A,A
        ADD     A,C
        LD      C,A
        LD      B,0
        LD      HL,HSTAB+19
        LD      DE,HSTAB+24
        LDDR                            ; the entries below move down one place
HE4:    LD      A,(HSPOS)
        CALL    HM_PTR
        LD      (KIBUF),HL
        LD      A,' '
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        LD      DE,(SCORE)
        LD      (HL),E
        INC     HL
        LD      (HL),D
        CALL    STORY_HEAD
        LD      HL,HM_ET
        CALL    HM_TXTS
        LD      HL,(SCORE)
        LD      B,92
        CALL    HM_NUMLINE
        LD      A,SFX_WIN
        CALL    SFX_PLAY
        XOR     A
        LD      (PWCNT),A
        LD      HL,HM_FIELD
        LD      (KIDRAW),HL
        LD      A,3
        LD      (KIMAX),A
        LD      A,1
        LD      (KIMIN),A
        LD      (KIDIG),A
        CALL    HM_FIELD
        CALL    DISP_ON
        CALL    KEYIN
        LD      A,(PWCNT)               ; letters that were typed and deleted again become spaces
        LD      E,A
        LD      D,0
        LD      HL,(KIBUF)
        ADD     HL,DE
HE5:    LD      A,E
        CP      3
        JR      NC,HE6
        LD      (HL),' '
        INC     HL
        INC     E
        JR      HE5
HE6:    LD      C,1                     ; the table, the new entry in the other colour
        CALL    HM_SHOW
        CALL    WAIT_FIRE
        LD      A,$FF
        LD      (HSPOS),A
        RET

; HM_FIELD: the letters typed so far (_ for the rest), scale 2, centred at y = 152
HM_FIELD:
        LD      HL,(KIBUF)
        LD      DE,LINEBUF
        LD      A,(PWCNT)
        LD      C,A
        LD      B,3
HF1:    LD      A,C
        OR      A
        LD      A,'_'
        JR      Z,HF2
        LD      A,(HL)
        DEC     C
HF2:    LD      (DE),A
        INC     DE
        INC     HL
        DJNZ    HF1
        XOR     A
        LD      (DE),A
        LD      B,72
        LD      C,152
        LD      D,48
        LD      E,18
        XOR     A
        CALL    FILLR
        LD      HL,LINEBUF
        LD      A,2
        LD      B,152
        LD      C,2
        JP      HM_LINE

HM_ET:  DB      60,2,2
        DW      HM_T7
        DB      130,1,1
        DW      HM_T8
        DB      0
HM_T5:  DB      "HIGH SCORES",0
HM_T6:  DB      "PRESS FIRE",0
HM_T7:  DB      "NEW HIGH SCORE!",0
HM_T8:  DB      "ENTER YOUR INITIALS",0
; sprite positions (y, x): 4 stars, 4 bombs; beside the table, never over it
HM_POS: DB      80,10, 150,228, 192,10, 112,228
        DB      104,12, 82,228, 172,226, 140,8
