; ============================================================
; hsbonus.asm -- the time bonus screen. Assembled after the main code (main.sym), placed by build.py in the free tail of
; ROM bank 3, run through HSB_CALL.
; ============================================================
        INCLUDE "main.sym"
        ORG     HSB_ORG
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
        LD      A,(BPTS)
        LD      L,A
        LD      H,0
        LD      B,138
        CALL    HM_NUMLINE
        CALL    DISP_ON
HB1:    LD      A,(BSEC)
        LD      L,A
        LD      H,0
        LD      B,96
        CALL    HM_NUMLINE
        LD      HL,(SCORE)
        LD      B,180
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
        LD      A,SFX_CATCH
        CALL    SFX_PLAY
        LD      BC,2
        CALL    WAIT_FRAMES
        JR      HB1
HB9:    LD      BC,90
        JP      WAIT_FRAMES
