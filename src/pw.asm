; ============================================================
; pw.asm -- level codes: the code of a level is never stored; it is computed from the level number
; (KGEN) and an entered code is checked by computing the codes of all 16 levels (KCHK).
; ============================================================
PWBUF   EQU $C490               ; 9 bytes: computed code + 0
PWIN    EQU $C4A0               ; 9 bytes: typed code
PWSHOW  EQU $C4B0               ; 9 bytes: what is shown (typed letters + _)

; KGEN: A = level (0..15) -> PWBUF = 8 letters
KGEN:
        LD      HL,PWBUF
        XOR     $C3
        LD      D,A
        LD      E,$2B
        LD      B,12
KG1:    LD      A,D
        ADD     A,A
        ADD     A,A
        ADD     A,D
        ADD     A,E
        ADD     A,$40
        LD      D,A
        LD      A,E
        RLCA
        RLCA
        RLCA
        XOR     D
        LD      E,A
        LD      A,B
        CP      9
        JR      NC,KG3                  ; first rounds only mix
        LD      A,D
        XOR     E
KG2:    CP      26
        JR      C,KG4
        SUB     26
        JR      KG2
KG4:    ADD     A,'A'
        LD      (HL),A
        INC     HL
KG3:    DJNZ    KG1
        XOR     A
        LD      (HL),A
        RET

; KCHK: PWIN (8 letters) -> A = level+1 when it is the code of a level, else 0
KCHK:
        LD      B,0
KC1:    PUSH    BC
        LD      A,B
        CALL    KGEN
        POP     BC
        LD      HL,PWBUF
        LD      DE,PWIN
        LD      C,8
KC2:    LD      A,(DE)
        CP      (HL)
        JR      NZ,KC3
        INC     HL
        INC     DE
        DEC     C
        JR      NZ,KC2
        LD      A,B
        INC     A
        RET
KC3:    INC     B
        LD      A,B
        CP      NUM_LEVELS
        JR      C,KC1
        XOR     A
        RET

; ---- code entry screen. Returns A = level+1, or 0 when cancelled (ESC) ----
PW_ENTRY:
        CALL    DISP_OFF
        CALL    CLS_BLACK
        CALL    SPR_HIDE_ALL
        LD      A,2
        LD      (TSC),A
        LD      A,36
        LD      (TY),A
        LD      HL,TXT_PWT
        LD      A,15
        CALL    PRINT_CENTER_SH
        LD      A,1
        LD      (TSC),A
        LD      A,164
        LD      (TY),A
        LD      HL,TXT_PWK
        LD      A,15
        CALL    PRINT_CENTER_SH
        XOR     A
        LD      (PWCNT),A
        LD      HL,PWIN
        LD      (KIBUF),HL
        LD      HL,PW_SHOW
        LD      (KIDRAW),HL
        LD      A,8
        LD      (KIMAX),A
        LD      (KIMIN),A
        XOR     A
        LD      (KIDIG),A
        CALL    PW_SHOW
        CALL    DISP_ON
PE_LOOP:
        CALL    KEYIN
        CP      27
        JR      NZ,PE_OK
PE_ESC: XOR     A
        RET
PE_OK:  CALL    KCHK
        OR      A
        RET     NZ
        LD      A,1                     ; wrong code
        LD      (TSC),A
        LD      A,134
        LD      (TY),A
        LD      HL,TXT_PWW
        LD      A,14
        CALL    PRINT_CENTER_SH
        LD      BC,100
PE_W:   PUSH    BC
        CALL    WAITVB
        POP     BC
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,PE_W
        LD      A,40
        LD      (FX),A
        LD      A,130
        LD      (FY),A
        LD      A,176
        LD      (FW),A
        LD      A,16
        LD      (FH),A
        XOR     A
        LD      (FC),A
        CALL    FILL
        XOR     A
        LD      (PWCNT),A
        CALL    PW_SHOW
        JP      PE_LOOP

; KEYIN: text entry. KIBUF = buffer, KIMAX / KIMIN = most / fewest characters, KIDIG = digits allowed, KIDRAW = redraw
; routine; the count is PWCNT. Returns A = 13 (ENTER, at least KIMIN typed) or 27 (ESC).
KEYIN:
        CALL    KILBUF
        DI
KI_LOOP:
        CALL    WAITVB
        CALL    SOUND_UPDATE
        CALL    RAND8
        CALL    CHSNS
        DI
        JR      Z,KI_LOOP
        CALL    CHGET
        DI
        CP      27
        RET     Z
        CP      13
        JR      Z,KI_OK
        CP      8
        JR      Z,KI_BS
        CP      'a'
        JR      C,KI_UP
        CP      'z'+1
        JR      NC,KI_UP
        AND     $DF                     ; always capitals
KI_UP:  LD      C,A
        CP      'A'
        JR      C,KI_NL
        CP      'Z'+1
        JR      C,KI_CH
KI_NL:  LD      A,(KIDIG)
        OR      A
        JR      Z,KI_LOOP
        LD      A,C
        CP      '0'
        JR      C,KI_LOOP
        CP      '9'+1
        JR      NC,KI_LOOP
KI_CH:  LD      A,(PWCNT)
        LD      HL,KIMAX
        CP      (HL)
        JR      NC,KI_LOOP
        LD      E,A
        LD      D,0
        LD      HL,(KIBUF)
        ADD     HL,DE
        LD      (HL),C
        INC     A
KI_ST:  LD      (PWCNT),A
        LD      HL,(KIDRAW)
        LD      DE,KI_LOOP
        PUSH    DE
        JP      (HL)
KI_BS:  LD      A,(PWCNT)
        OR      A
        JR      Z,KI_LOOP
        DEC     A
        JR      KI_ST
KI_OK:  LD      A,(PWCNT)
        LD      HL,KIMIN
        CP      (HL)
        JR      C,KI_LOOP
        LD      A,13
        RET

; PW_SHOW: the typed letters followed by underscores (8 positions)
PW_SHOW:
        LD      HL,PWSHOW
        LD      DE,PWIN
        LD      A,(PWCNT)
        LD      B,A
        LD      C,8
PS1:    LD      A,'_'
        LD      (HL),A
        LD      A,B
        OR      A
        JR      Z,PS2
        LD      A,(DE)
        LD      (HL),A
        DEC     B
PS2:    INC     HL
        INC     DE
        DEC     C
        JR      NZ,PS1
        XOR     A
        LD      (HL),A
        LD      A,60
        LD      (FX),A
        LD      A,92
        LD      (FY),A
        LD      A,136
        LD      (FW),A
        LD      A,22
        LD      (FH),A
        XOR     A
        LD      (FC),A
        CALL    FILL
        LD      A,2
        LD      (TSC),A
        LD      A,96
        LD      (TY),A
        LD      HL,PWSHOW
        LD      A,15
        JP      PRINT_CENTER_SH

TXT_PWT: DB     "ENTER PASSWORD",0
TXT_PWK: DB     "ENTER = OK     ESC = BACK",0
TXT_PWW: DB     "WRONG PASSWORD",0
