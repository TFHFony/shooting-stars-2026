; ============================================================
; intro.asm -- "FONY PRESENTS" start-up screen
; Everything lives in VRAM page 1 (nothing is copied while scrolling):
;   FONY logo      rows 0..69
;   PRESENTS       rows 80..117   (palette entries 8..10, black until faded in)
; The VDP vertical scroll register R#23 moves the logo up from the bottom.
; R#23 wraps over 256 lines, so the first 40 screen lines are pointed at black
; rows with a line-compare poll, and R#23 is switched to the real value there.
; Fire skips the intro.
; ============================================================
INTRO_R23_START EQU 44                  ; logo row 0 sits just below the bottom edge (line 212)
INTRO_R23_END   EQU 200                 ; logo row 0 on screen line 56 (a little above the middle)
INTRO_MASK_ROW  EQU 210                 ; rows 210..249 are black: shown on lines 0..39
INTRO_MASK_LINE EQU 39                  ; screen line where R#23 is switched to the real scroll value
INTRO_R19       EQU (INTRO_MASK_LINE+INTRO_MASK_ROW)&255   ; the VDP compares R#19 with line + R#23
INTRO_STEP      EQU 3                   ; scroll speed in lines per frame

INTRO:
        CALL    DISP_OFF
        CALL    SND_QUIET
        CALL    SPR_HIDE_ALL
        CALL    CLS_PAGE1
        LD      A,6
        CALL    LOADIMG                 ; FONY logo -> page 1 rows 0..69
        LD      A,7
        CALL    LOADIMG                 ; PRESENTS  -> page 1 rows 80..117
        CALL    SETPAL_FONY
        LD      B,$3F
        LD      C,2
        CALL    VDPW                    ; display VRAM page 1
        LD      B,INTRO_MASK_ROW
        LD      C,23
        CALL    VDPW
        LD      B,INTRO_R19
        LD      C,19
        CALL    VDPW
        LD      A,INTRO_R23_START
        LD      (INTY),A
        XOR     A
        LD      (INTFR),A
        XOR     A
        LD      (FADELV),A
        ; the screen is switched on inside the loop, right after the vertical blank,
        ; so the first frame already shows the black mask rows at the top
        ; ---- phase 1: hardware scroll ----
IN_SCROLL:
        CALL    WAITVB
        LD      B,INTRO_MASK_ROW        ; lines 0..39 -> black rows
        LD      C,23
        CALL    VDPW
        LD      A,1
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A                 ; status register 1
        IN      A,($99)                 ; clear the line flag
IN_POLL:
        IN      A,($99)
        RRA
        JR      NC,IN_POLL              ; wait until line 39 has been drawn
        LD      A,(INTY)
        LD      B,A
        LD      C,23
        CALL    VDPW                    ; real scroll value for the rest of the frame
        CALL    DISP_ON                 ; first frame: the screen only comes on here, so nothing is shown before it
        XOR     A
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A                 ; back to status register 0
        CALL    READ_FIRE
        OR      A
        JP      NZ,IN_EXIT
        LD      A,(INTY)
        CP      INTRO_R23_END
        JR      NC,IN_SCROLLED
        LD      B,INTRO_STEP
        LD      A,(HZLIM)
        CP      60
        JR      Z,IN_STP
        LD      A,(INTFR)               ; 50 Hz: 3.6 lines per frame (3 or 4)
        ADD     A,3
        CP      5
        JR      C,IN_F1
        SUB     5
        INC     B
IN_F1:  LD      (INTFR),A
IN_STP: LD      A,(INTY)
        ADD     A,B
        CP      INTRO_R23_END+1
        JR      C,IN_ST2
        LD      A,INTRO_R23_END
IN_ST2: LD      (INTY),A
        JR      IN_SCROLL
IN_SCROLLED:
        ; ---- short pause ----
        LD      B,20
IN_P1:  PUSH    BC
        CALL    WAITVB
        CALL    READ_FIRE
        POP     BC
        OR      A
        JP      NZ,IN_EXIT
        DJNZ    IN_P1
        ; ---- phase 2: PRESENTS fades in (palette entries 8..10) ----
        LD      HL,0
        LD      (IFRM),HL
IN_FADE:
        CALL    WAITVB
        LD      A,8
        OUT     ($99),A
        LD      A,$90
        OUT     ($99),A                 ; palette pointer = entry 8
        LD      A,(FADELV)
        LD      L,A
        LD      H,0
        ADD     HL,HL
        LD      D,H
        LD      E,L
        ADD     HL,HL
        ADD     HL,DE                   ; level * 6
        LD      DE,PRES_FADE
        ADD     HL,DE
        LD      B,6
        LD      C,$9A
        OTIR
        CALL    READ_FIRE
        OR      A
        JP      NZ,IN_EXIT
        LD      HL,(IFRM)
        INC     HL
        LD      (IFRM),HL
        LD      A,L
        AND     3
        JR      NZ,IN_NOF               ; fade level rises every 4 frames up to 7
        LD      A,(FADELV)
        CP      7
        JR      NC,IN_NOF
        INC     A
        LD      (FADELV),A
IN_NOF: LD      A,L
        CP      170                     ; about 3 seconds in total
        JR      C,IN_FADE
IN_EXIT:
        LD      B,$1F
        LD      C,2
        CALL    VDPW                    ; back to display page 0
        LD      B,0
        LD      C,23
        CALL    VDPW                    ; scroll register back to 0
        RET

SETPAL_FONY:
        CALL    SETPAL0
        LD      HL,PAL_FONY
        LD      B,32
        JP      SETPAL

; CLS_PAGE1: HMMV, whole of VRAM page 1 (256 x 256) to colour 0
CLS_PAGE1:
        CALL    WAIT_CE
        LD      A,36
        OUT     ($99),A
        LD      A,$91
        OUT     ($99),A
        LD      C,$9B
        XOR     A
        OUT     (C),A                   ; DX low
        OUT     (C),A                   ; DX high
        OUT     (C),A                   ; DY low
        LD      A,1
        OUT     (C),A                   ; DY high = page 1
        XOR     A
        OUT     (C),A                   ; NX low
        LD      A,1
        OUT     (C),A                   ; NX high  (256)
        XOR     A
        OUT     (C),A                   ; NY low
        LD      A,1
        OUT     (C),A                   ; NY high  (256)
        XOR     A
        OUT     (C),A                   ; colour 0
        OUT     (C),A                   ; argument
        LD      A,$C0                   ; HMMV
        OUT     (C),A
        JP      WAIT_CE
