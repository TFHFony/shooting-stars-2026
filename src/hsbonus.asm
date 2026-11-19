; ============================================================
; hsbonus.asm -- the time bonus screen (part of the code bank, included by main.asm)
; ============================================================
; ---- time bonus after a level: every second left is worth (level number) points ----
HM_BONUS:
        LD      A,(TIMELEFT)
        LD      (BSEC),A
        LD      A,(LEVEL)
        INC     A
        LD      (BPTS),A
        CALL    STORY_HEAD
        LD      HL,HM_BT
        CALL    HM_TXTS
        CALL    DISP_ON
HB1:    LD      A,(BSEC)
        LD      L,A
        LD      H,0
        LD      B,96
        CALL    HM_NUMLINE
        LD      HL,(SCORE)
        LD      B,138
        CALL    HM_NUMLINE
        LD      A,(BSEC)
        OR      A
        JR      Z,HB9
        DEC     A
        LD      (BSEC),A
        LD      A,(BPTS)
        LD      E,A
        LD      D,0
        LD      HL,(SCORE)
        ADD     HL,DE
        LD      (SCORE),HL
        LD      A,SFX_BIP
        CALL    SFX_PLAY
        LD      BC,4
        CALL    WAIT_FRAMES
        JR      HB1
HB9:    ; every 5th level (5, 10, 15, 20) an extra life, unless there are 9 already
        LD      A,(LEVEL)
        INC     A
HB10:   SUB     5
        JR      Z,HB11
        JR      NC,HB10
        JR      HB12
HB11:   LD      A,(LIVES)
        CP      9
        JR      NC,HB12
        INC     A
        LD      (LIVES),A
        LD      HL,HM_LIFE
        LD      B,170
        LD      C,2
        LD      A,2
        CALL    HM_LINE
        LD      A,SFX_LONG
        CALL    SFX_PLAY
        LD      BC,60
        CALL    WAIT_FRAMES
HB12:   LD      BC,90
        JP      WAIT_FRAMES
