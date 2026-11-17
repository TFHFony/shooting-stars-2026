; ============================================================
; story.asm -- the story screen shown before the first level (and in the attract mode before the demo level)
; ============================================================

; STORY: A = 0 no prompt (attract mode), A <> 0 "PRESS FIRE". Screen is cleared, title on top, the story spread over the
; screen with a few stars and bombs (same sprites as in the game: star body + white core, bomb).
STORY:
        PUSH    AF
        CALL    STORY_HEAD
        JR      ST_LINES0
; STORY_HEAD: state 5, screen cleared, "SHOOTING STARS (C) FONY 2026" on top (also used by the high-score screens)
STORY_HEAD:
        LD      A,5
        LD      (STATE),A
        CALL    DISP_OFF
        XOR     A
        CALL    SETPAL_GAME
        CALL    SPR_HIDE_ALL
        CALL    CLS_BLACK
        LD      A,2
        LD      (TSC),A
        LD      A,10
        LD      (TY),A
        LD      HL,TXT_TITLE
        LD      A,2
        CALL    PRINT_CENTER_SH
        LD      A,1
        LD      (TSC),A
        LD      A,30
        LD      (TY),A
        LD      HL,TXT_SUB
        LD      A,2
        CALL    PRINT_CENTER_SH
        RET
ST_LINES0:
        LD      HL,ST_LINES
ST1:    LD      A,(HL)
        OR      A
        JR      Z,ST2
        INC     HL
        LD      (TY),A
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        PUSH    HL
        EX      DE,HL
        LD      A,5
        CALL    PRINT_CENTER_SH
        POP     HL
        JR      ST1
ST2:    POP     AF
        OR      A
        JR      Z,ST3
        LD      A,200
        LD      (TY),A
        LD      HL,TXT_PRESS
        LD      A,1
        CALL    PRINT_CENTER_SH
ST3:    LD      HL,ST_STARS
; ST_SPRITES: HL = 8 positions (y, x): 4 stars, then 4 bombs. Sprite colours: planes 0..3 white cores, 4..7 star bodies,
; 8..11 bombs; then the screen is switched on.
ST_SPRITES:
        PUSH    HL
        XOR     A
ST4:    PUSH    AF
        LD      B,0
        LD      C,4
        CALL    SETSPRCOL
        POP     AF
        INC     A
        CP      4
        JR      NZ,ST4
        LD      B,0
        LD      C,0
        LD      A,4
        CALL    SETSPRCOL
        LD      B,0
        LD      C,2
        LD      A,5
        CALL    SETSPRCOL
        LD      B,0
        LD      C,0
        LD      A,6
        CALL    SETSPRCOL
        LD      B,0
        LD      C,0
        LD      A,7
        CALL    SETSPRCOL
        LD      A,8
ST5:    PUSH    AF
        LD      B,1
        LD      C,3
        CALL    SETSPRCOL
        POP     AF
        INC     A
        CP      12
        JR      NZ,ST5
        ; sprite attributes
        CALL    SPR_HIDE_ALL_SHADOW
        POP     HL
        LD      IX,SPRSH
        LD      B,4
ST6:    LD      A,(HL)
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      (IX+0),A
        LD      (IX+1),C
        LD      (IX+2),16               ; white core
        LD      (IX+16),A
        LD      (IX+17),C
        LD      (IX+18),0               ; star body
        LD      DE,4
        ADD     IX,DE
        DJNZ    ST6
        LD      DE,16
        ADD     IX,DE
        LD      B,4
ST7:    LD      A,(HL)
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      (IX+0),A
        LD      (IX+1),C
        LD      (IX+2),4                ; bomb
        LD      DE,4
        ADD     IX,DE
        DJNZ    ST7
        CALL    SPR_UPDATE
        JP      DISP_ON

; STORY_TIMED: wait 10 s (the title tune keeps playing). A = 1 when fire was pressed, 0 on time out
STORY_TIMED:
        LD      C,10
SW0:    LD      A,(HZLIM)
        LD      B,A
        PUSH    BC
SW1:    PUSH    BC
        CALL    WAITVB
        CALL    RAND8
        CALL    READ_FIRE
        POP     BC
        OR      A
        JR      NZ,SW9
        DJNZ    SW1
        POP     BC
        DEC     C
        JR      NZ,SW0
        XOR     A
        RET
SW9:    POP     BC
        LD      A,1
        RET

; sprite positions (y, x): 4 stars, 4 bombs. Placed beside the text lines, never over them.
ST_STARS: DB    51,12, 137,236, 193,216, 101,20
ST_BOMBS: DB    53,228, 139,8, 193,24, 97,226

ST_LINES:
        DB      54
        DW      TS_01
        DB      63
        DW      TS_02
        DB      78
        DW      TS_03
        DB      87
        DW      TS_04
        DB      96
        DW      TS_05
        DB      105
        DW      TS_06
        DB      120
        DW      TS_07
        DB      129
        DW      TS_08
        DB      138
        DW      TS_09
        DB      147
        DW      TS_10
        DB      162
        DW      TS_11
        DB      171
        DW      TS_12
        DB      180
        DW      TS_13
        DB      0
TS_01:  DB      "SAVE FUTURE EARTH FROM",0
TS_02:  DB      "A FATAL ERROR IN 2048.",0
TS_03:  DB      "MR. ERROR IS SHOOTING",0
TS_04:  DB      "HIGH-ENERGY STARS TOWARDS",0
TS_05:  DB      "THE PLANET AND YOU HAVE",0
TS_06:  DB      "TO CATCH THEM ALL!",0
TS_07:  DB      "BUT BEWARE! HE IS ALSO",0
TS_08:  DB      "DROPPING BOMBS THAT WILL",0
TS_09:  DB      "CAUSE AN ILLEGAL FUNCTION",0
TS_10:  DB      "CALL AND COST YOU TIME!",0
TS_11:  DB      "TWENTY-ONE ATTACK WAVES WILL",0
TS_12:  DB      "COME YOUR WAY!",0
TS_13:  DB      "SAVE EARTH... SAVE THE GALAXY!",0
