; ============================================================
; SHOOTING STARS 2026  --  MSX2 ROM (ASCII16 mapper, 64 KB)
; bank 0 = code (this file), banks 1..3 = Pletter packed graphics
; ============================================================
        ORG     $4000
        DB      "AB"
        DW      INIT
        DW      0,0,0,0,0,0

        INCLUDE "equ.asm"

INIT:
        DI
        LD      SP,$F300
        LD      A,($FFF1)               ; BIOS shadow of R#18 (display adjust): restored after every quake level
        LD      (ADJ0),A
        CALL    SETP2
        XOR     A
        LD      (BANK1),A
        INC     A
        LD      (BANK2),A
        XOR     A
        LD      (CLIKSW),A
        LD      A,5
        CALL    CHGMOD                  ; SCREEN 5
        DI
        LD      A,(RG1SAV)
        OR      2                       ; 16x16 sprites
        LD      (R1VAL),A
        LD      B,A
        LD      C,1
        CALL    VDPW
        LD      A,(RG8SAV)
        AND     $DD                     ; sprites on, colour 0 transparent
        LD      B,A
        LD      C,8
        CALL    VDPW
        LD      A,(RG9SAV)
        OR      $80                     ; 212 lines
        LD      B,A
        LD      C,9
        CALL    VDPW
        LD      B,0
        LD      C,7
        CALL    VDPW                    ; backdrop colour 0
        LD      B,$DF
        LD      C,5
        CALL    VDPW                    ; sprite attribute table $EE00 (bits A14..A7)
        LD      B,1
        LD      C,11
        CALL    VDPW                    ; ... A16, A15
        LD      B,30
        LD      C,6
        CALL    VDPW                    ; sprite patterns $F000
        CALL    GICINI
        DI
        CALL    SOUND_INIT
        CALL    LOAD_FONT
        DI
        CALL    SPR_PATTERNS
        LD      A,(RG9SAV)
        AND     2
        LD      A,60
        JR      Z,IN1
        LD      A,50
IN1:    LD      (HZLIM),A
        LD      HL,$ACE1
        LD      (V_RND),HL
        XOR     A
        LD      (STARTLV),A
        LD      (UDON),A
        LD      (REVF),A
        LD      (ATT),A
        LD      (SONGON),A
        LD      (UP_MIR),A              ; the intro loads pictures before any level has set this
        LD      (QSPR),A
        CALL    HOOK_INSTALL            ; the tune is played from the BIOS interrupt hooks
        CALL    HS_INIT
        XOR     A
        LD      (SFXPTR),A
        LD      (SFXPTR+1),A

        IFDEF WINONLY
        JP      VICTORY                 ; win-screen-only build
        ENDIF
        IFNDEF WINONLY
        CALL    INTRO                   ; FONY PRESENTS start-up screen
        DI
        CALL    SPR_PATTERNS            ; the intro used all of VRAM page 1
        ENDIF
; ------------------------------------------------------------
TITLE:
        XOR     A
        LD      (STATE),A
        CALL    DISP_OFF
        CALL    SETPAL_LOGO
        CALL    SPR_HIDE_ALL
        LD      A,4
        CALL    LOADIMG
        LD      A,2
        LD      (TSC),A
        LD      A,10
        LD      (TY),A
        LD      HL,TXT_TITLE
        LD      A,15
        CALL    PRINT_CENTER_SH
        LD      A,1
        LD      (TSC),A
        LD      A,30
        LD      (TY),A
        LD      HL,TXT_SUB
        LD      A,15
        CALL    PRINT_CENTER_SH
        XOR     A
        LD      (SEL),A
        LD      (MNUP),A
        CALL    DRAW_MENU
        CALL    DISP_ON
        LD      A,(SONGON)
        OR      A
        CALL    Z,SONG_START            ; after a demo the tune just keeps playing
        CALL    WAIT_FIRE_T             ; 0 = START, 2 = PASSWORD, 1 = 30 s idle, 3 = back from the picture
        CP      3
        JP      Z,TITLE
        OR      A
        JR      Z,TSTART
        CP      2
        JR      Z,TPW
        CALL    ATTRACT                 ; 30 s idle: demo level
        JR      Z,TSTART2               ; fire during the demo starts the game
        JP      TITLE
TPW:    CALL    PW_ENTRY
        OR      A
        JP      Z,TITLE
        DEC     A
        LD      (PWLV),A
        LD      A,1
        CALL    STORY
        CALL    WAIT_FIRE
        CALL    SONG_STOP
        LD      A,(PWLV)
        LD      (LEVEL),A
        CALL    NEWGAME                 ; score 0, 3 lives
        JP      NEXT_ATTEMPT
TSTART: LD      A,1
        CALL    STORY
        CALL    WAIT_FIRE
TSTART2: CALL   SONG_STOP
        LD      A,(STARTLV)
        LD      (LEVEL),A
        CALL    NEWGAME

NEXT_ATTEMPT:
        CALL    LOAD_LEVEL
        CALL    MISSION_SCREEN
        CALL    PLAY_LEVEL
        LD      A,(RESULT)
        OR      A
        JR      NZ,FAILED
        ; ---- won ----
        CALL    SPR_HIDE_ALL
        LD      A,SFX_WIN
        CALL    SFX_PLAY
        LD      HL,TXT_DONE1
        LD      DE,TXT_DONE2
        CALL    PANEL
        LD      A,3
        LD      (STATE),A
        LD      BC,140
        CALL    WAIT_FRAMES
        CALL    HM_BONUS                ; time bonus: seconds left x level number -> score
        LD      A,(LEVEL)
        INC     A
        LD      (LEVEL),A
        CP      NUM_LEVELS
        JR      NZ,NEXT_ATTEMPT
        JP      VICTORY
FAILED:
        CALL    SPR_HIDE_ALL
        LD      A,SFX_LOSE
        CALL    SFX_PLAY
        LD      HL,TXT_UP1
        LD      DE,TXT_UP2
        CALL    PANEL
        LD      A,3
        LD      (STATE),A
        LD      BC,130
        CALL    WAIT_FRAMES
        LD      A,(LIVES)
        DEC     A
        LD      (LIVES),A
        JR      NZ,NEXT_ATTEMPT
        ; ---- game over ----
        LD      A,SFX_OVER
        CALL    SFX_PLAY
        LD      A,(LEVEL)
        CALL    KGEN
        CALL    PANEL_PW
        LD      A,3
        LD      (STATE),A
        CALL    WAIT_FIRE
        CALL    HM_END                  ; high score? name entry + table
        JP      TITLE

VICTORY:
        LD      A,4
        LD      (STATE),A
        CALL    DISP_OFF
        CALL    SND_QUIET
        CALL    SETPAL_VICTORY
        CALL    SPR_HIDE_ALL
        LD      A,5
        CALL    LOADIMG
        LD      A,2
        LD      (TSC),A
        LD      A,12
        LD      (TY),A
        LD      HL,TXT_V1
        LD      A,15
        CALL    PRINT_CENTER_SH
        LD      A,1
        LD      (TSC),A
        LD      A,36
        LD      (TY),A
        LD      HL,TXT_V2
        LD      A,15
        CALL    PRINT_CENTER_SH
        LD      A,48
        LD      (TY),A
        LD      HL,TXT_V3
        LD      A,15
        CALL    PRINT_CENTER_SH
        LD      A,201
        LD      (TY),A
        LD      HL,TXT_V4
        LD      A,15
        CALL    PRINT_CENTER_SH
        XOR     A
        LD      (VICPH),A
        LD      (VICFR),A
        LD      HL,0
        LD      (WAITC),HL
        CALL    SONG_START_WIN
        EI                              ; drop a frame interrupt left over from loading: the first WAITVB must wait
        NOP                             ; for a real vertical blank
        DI
VIC_LOOP:
        CALL    WAITVB
        CALL    SOUND_UPDATE
        CALL    SETPAL_VICTORY          ; upper palette, written during the vertical blank
        CALL    DISP_ON                 ; first frame: the screen comes on here, so both palettes are right at once
        LD      B,VIC_SPLIT
        LD      C,19
        CALL    VDPW                    ; line compare for the colour split
        LD      A,1
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A                 ; status register 1
        IN      A,($99)                 ; clear a pending line flag
VIC_POLL:
        IN      A,($99)
        RRA
        JR      NC,VIC_POLL             ; wait for the line (FH flag)
        XOR     A
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A                 ; back to status register 0
        CALL    VIC_LOWPAL              ; lower palette, entries 1..15 (entry 0 is the same in both)
        EI                              ; take a frame interrupt that came in during the poll NOW: left pending, it would
        NOP                             ; end the next WAITVB at once and the upper palette would be written below the
        DI                              ; split, so the loop stayed a frame out of step (star pile in the sky colours)
        LD      HL,(WAITC)
        INC     HL
        LD      (WAITC),HL
        LD      A,(VICFR)
        INC     A
        CP      4
        JR      C,VIC_NA
        LD      A,(VICPH)               ; neon grid: rotate the four line shades
        INC     A
        AND     3
        LD      (VICPH),A
        XOR     A
VIC_NA: LD      (VICFR),A
        LD      HL,(WAITC)
        LD      A,H
        OR      A
        JR      Z,VIC_LOOP              ; ignore the fire button for the first 256 frames
        CALL    RAND8
        CALL    READ_FIRE
        OR      A
        JR      Z,VIC_LOOP
        IFDEF WINONLY
        JR      VIC_LOOP                ; win-screen-only build: stay on this screen
        ELSE
        CALL    SONG_STOP
        CALL    HM_WIN
        CALL    HM_END
        JP      TITLE
        ENDIF

; lower palette: entries 1..8 fixed, 9..12 the rotating grid shades, 13..15 fixed
VIC_LOWPAL:
        LD      A,1
        OUT     ($99),A
        LD      A,$90
        OUT     ($99),A
        LD      C,$9A
        LD      HL,PAL_VICTORY_LOW+2
        LD      B,16
        OTIR
        LD      A,(VICPH)
        ADD     A,A
        LD      E,A
        LD      D,0
        LD      HL,VIC_SH
        ADD     HL,DE
        LD      B,8
        OTIR
        LD      HL,PAL_VICTORY_LOW+26
        LD      B,6
        OTIR
        RET

SETPAL_VICTORY:
        CALL    SETPAL0
        LD      HL,PAL_VICTORY
        LD      B,32
        JP      SETPAL

; ------------------------------------------------------------
; ATTRACT: random level played by the computer, title tune keeps playing. Z on return = fire was pressed
ATTRACT:
        LD      C,0                     ; no prompt
        CALL    HM_SHOW                 ; high scores (10 s), then the story, then the demo level; fire starts the game
        CALL    STORY_TIMED
        OR      A
        JR      NZ,AT_FIRE
        XOR     A
        CALL    STORY                   ; story screen, no prompt
        CALL    STORY_TIMED
        OR      A
        JR      Z,AT_GO
AT_FIRE:
        LD      A,2                     ; fire: start the game
        LD      (RESULT),A
        CP      2
        RET
AT_GO:  LD      A,NUM_LEVELS
        CALL    RANDRANGE
        LD      (LEVEL),A
        LD      A,3
        LD      (LIVES),A
        LD      A,1
        LD      (ATT),A
        CALL    LOAD_LEVEL
        CALL    PLAY_LEVEL
        XOR     A
        LD      (ATT),A
        LD      A,(RESULT)
        CP      2
        RET
; ------------------------------------------------------------
; PLAY_LEVEL: RESULT = 0 won, 1 time up, 2 fire pressed during the demo
PLAY_LEVEL:
        CALL    DISP_OFF
        LD      A,1
        LD      (QKT),A                 ; first quake step at once
        CALL    FADE_BUILD
        LD      D,0
        CALL    FADE_SET                ; palette black: the level fades in
        LD      A,(LV_BG)
        RLCA
        RLCA
        AND     3                       ; bit 6 of the bg byte: mirror left/right, bit 7: upside down
        PUSH    AF
        AND     1
        LD      (UP_MIR),A
        LD      A,(LV_BG)
        AND     $3F
        CALL    LOADIMG
        XOR     A
        LD      (UP_MIR),A
        POP     AF
        AND     2
        CALL    NZ,FLIP_SCREEN
        LD      A,(LV_QUAKE)
        OR      A
        CALL    NZ,CLR_BELOW            ; quake scroll shows the rows below the picture
        XOR     A
        LD      (UDON),A
        LD      A,(LV_FLAGS)
        AND     2
        JR      Z,PL_NOUD
        LD      (UDON),A                ; upside down level: flip the picture, the sprite patterns and colour tables
        CALL    FLIP_SCREEN
        CALL    SPR_PATTERNS_FLIP
PL_NOUD:
        LD      A,(LV_FLAGS)
        AND     1
        LD      (REVF),A                ; start with normal or reversed controls
        CALL    SETUP_CART_COLS
        CALL    SPARK_COLS
        CALL    CLEAR_OBJS
        XOR     A
        LD      (GOT),A
        LD      (CXL),A
        LD      (CVXL),A
        LD      (CVXH),A
        LD      (FRAMECNT),A
        LD      (FLASHT),A
        LD      (DIRV),A
        LD      A,120
        LD      (CXH),A
        LD      A,(LV_TIME)
        LD      (TIMELEFT),A
        LD      A,20
        LD      (SPAWNT),A
        CALL    HUD_DRAW
        XOR     A
        LD      (HUDDIRTY),A
        CALL    SPR_HIDE_ALL_SHADOW
        LD      HL,SPRSH+8              ; planes 2..9: cores and bodies of the 4 objects
        LD      B,8
PL_HS:  LD      (HL),HIDEY
        INC     HL
        INC     HL
        INC     HL
        INC     HL
        DJNZ    PL_HS
        CALL    CART_SPRITES
        CALL    SPR_UPDATE
        CALL    SND_QUIET
        CALL    DISP_ON
        CALL    FADE_IN
        LD      A,2
        LD      (STATE),A
PL_LOOP:
        CALL    WAITVB
        CALL    SPR_UPDATE
        LD      A,(ATT)
        OR      A
        JR      Z,PL_NORM
        CALL    ATT_AI
        OR      A
        JP      NZ,PL_FIRE
        JR      PL_GO
PL_NORM:
        CALL    SOUND_UPDATE
        CALL    READ_DIR
PL_GO:  CALL    QUAKE_STEP
        CALL    MOVE_CART
        CALL    CART_SPRITES
        CALL    UPDATE_OBJS
        CALL    SPARK_UPDATE
        LD      A,(ATT)
        OR      A
        CALL    Z,FALL_SOUND
        ; spawning
        LD      A,(SPAWNT)
        OR      A
        JR      Z,PL_SPAWN
        DEC     A
        LD      (SPAWNT),A
        JR      PL_TIME
PL_SPAWN:
        CALL    SPAWN_OBJ
        LD      A,(LV_SINT)
        LD      B,A
        LD      A,(V_SPR)
        CALL    RANDRANGE
        ADD     A,B
        LD      (SPAWNT),A
PL_TIME:
        LD      A,(FRAMECNT)
        INC     A
        LD      B,A
        LD      A,(HZLIM)
        CP      B
        LD      A,B
        JR      NZ,PL_TSTORE
        XOR     A
        LD      (FRAMECNT),A
        LD      A,(TIMELEFT)
        OR      A
        JR      Z,PL_FLASH
        DEC     A
        LD      (TIMELEFT),A
        LD      A,(HUDDIRTY)
        OR      1
        LD      (HUDDIRTY),A
        LD      A,(TIMELEFT)
        OR      A
        JR      Z,PL_FLASH
        CP      6
        JR      NC,PL_FLASH
        LD      A,SFX_TICK
        CALL    SFX_PLAY
        JR      PL_FLASH
PL_TSTORE:
        LD      (FRAMECNT),A
PL_FLASH:
        LD      A,(FLASHT)
        OR      A
        JR      Z,PL_CHECK
        DEC     A
        LD      (FLASHT),A
        JR      NZ,PL_CHECK
        XOR     A
        CALL    SET_BORDER
PL_CHECK:
        LD      A,(HUDDIRTY)
        OR      A
        JR      Z,PL_CK2
        CALL    HUD_UPDATE
PL_CK2:
        LD      A,(GOT)
        LD      B,A
        LD      A,(LV_N)
        CP      B
        JR      Z,PL_WON
        JR      C,PL_WON
        LD      A,(TIMELEFT)
        OR      A
        JP      NZ,PL_LOOP
        LD      A,1
        LD      (RESULT),A
        JR      PL_END
PL_FIRE:
        LD      A,2
        LD      (RESULT),A
        JR      PL_END
PL_WON: XOR     A
        LD      (RESULT),A
PL_END: LD      A,(UDON)
        OR      A
        JR      Z,PL_E1
        XOR     A
        LD      (UDON),A
        CALL    SPR_PATTERNS            ; normal sprite patterns again
PL_E1:  CALL    QUAKE_END
        CALL    SND_QUIET
        XOR     A
        CALL    SET_BORDER
        RET

; ------------------------------------------------------------
; enable ROM in page 2 (same slot as page 1)
SETP2:
        CALL    RSLREG
        RRCA
        RRCA
        AND     3
        LD      C,A
        LD      B,0
        LD      HL,EXPTBL
        ADD     HL,BC
        LD      A,(HL)
        AND     $80
        OR      C
        LD      C,A
        INC     HL
        INC     HL
        INC     HL
        INC     HL
        LD      A,(HL)
        AND     $0C
        OR      C
        LD      H,$80
        CALL    ENASLT
        RET

        INCLUDE "vdp.asm"
        INCLUDE "text.asm"
        INCLUDE "unpack.asm"
        INCLUDE "intro.asm"
        INCLUDE "sound.asm"
        INCLUDE "song.asm"
        INCLUDE "game.asm"
        INCLUDE "pw.asm"
        INCLUDE "story.asm"
        INCLUDE "hs.asm"
        INCLUDE "hsmod.asm"
        INCLUDE "hsbonus.asm"
        INCLUDE "model.asm"

TXT_TITLE: DB   "SHOOTING STARS",0
TXT_SUB:   DB   "(C) FONY 2026",0
TXT_MS:    DB   "START",0
TXT_MP:    DB   "PASSWORD",0
TXT_PWL:   DB   "PASSWORD ",0
TXT_DONE1: DB   "LEVEL COMPLETE",0
TXT_DONE2: DB   "WELL DONE!",0
TXT_UP1:   DB   "TIME IS UP",0
TXT_UP2:   DB   "TRY AGAIN",0
TXT_GO1:   DB   "GAME OVER",0
TXT_V1:    DB   "CONGRATULATIONS",0
TXT_V2:    DB   "ALL STARS ARE CAUGHT!",0
TXT_V3:    DB   "YOU ARE A TRUE STAR CATCHER",0
TXT_V4:    DB   "PRESS FIRE",0

        INCLUDE "font.inc"
        INCLUDE "gfxtab.inc"
        INCLUDE "pal.inc"
        INCLUDE "sprites.inc"
        INCLUDE "levels.inc"

        DS      $8000-$,$FF             ; code must fit in one 16 KB bank
