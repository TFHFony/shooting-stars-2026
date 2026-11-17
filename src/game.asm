; ============================================================
; game.asm -- input, cart, falling objects, HUD, level flow
; ============================================================

; ---- random: xorshift16, A = H ----
RAND8:
        LD      HL,(V_RND)
        LD      A,H
        RRA
        LD      A,L
        RRA
        XOR     H
        LD      H,A
        LD      A,L
        RRA
        LD      A,H
        RRA
        XOR     L
        LD      L,A
        XOR     H
        LD      H,A
        LD      (V_RND),HL
        RET

; RANDRANGE: A = n (1..255) -> A = random 0..n-1
RANDRANGE:
        LD      C,A
        CALL    RAND8
        LD      HL,0
        LD      E,C
        LD      D,0
        LD      B,8
RR1:    ADD     HL,HL
        RLCA
        JR      NC,RR2
        ADD     HL,DE
RR2:    DJNZ    RR1
        LD      A,H
        RET

; ---- frame sync: let the BIOS interrupt run, then work with DI ----
WAITVB:
        EI
        HALT
        DI
        RET

; ---- input ----
; READ_FIRE: A <> 0 when space / fire pressed
READ_FIRE:
        XOR     A
        CALL    GTTRIG
        PUSH    AF
        LD      A,1
        CALL    GTTRIG
        POP     BC
        DI
        OR      B
        RET

; READ_DIR: DIRV = 0 none, 1 left, 2 right (cursors + joystick 1)
READ_DIR:
        XOR     A
        CALL    GTSTCK
        CALL    DIR_CLASS
        PUSH    AF
        LD      A,1
        CALL    GTSTCK
        CALL    DIR_CLASS
        POP     BC
        DI
        OR      B
        CP      3
        JR      NZ,RD1
        XOR     A
RD1:    LD      B,A
        LD      A,(REVF)
        OR      A
        LD      A,B
        JR      Z,RD2
        OR      A
        JR      Z,RD2
        XOR     3                       ; level 17: left is right
RD2:    LD      (DIRV),A
        RET
DIR_CLASS:
        LD      E,A
        LD      D,0
        LD      HL,DIRTAB
        ADD     HL,DE
        LD      A,(HL)
        RET
DIRTAB: DB      0,0,2,2,2,0,1,1,1

; ---- cart ----
MOVE_CART:
        LD      A,(LV_ICE)
        OR      A
        JR      NZ,MC_ICE
        ; direct control: V_CS pixels / frame
        LD      HL,0
        LD      A,(DIRV)
        CP      1
        JR      NZ,MC_D1
        LD      HL,(V_NCS)
        JR      MC_SETV
MC_D1:  CP      2
        JR      NZ,MC_SETV
        LD      HL,(V_CS)
MC_SETV:
        LD      (CVXL),HL
        JR      MC_POS
MC_ICE:
        LD      HL,(CVXL)
        LD      A,(DIRV)
        CP      1
        JR      Z,MC_ILEFT
        CP      2
        JR      Z,MC_IRIGHT
        ; friction
        BIT     7,H
        JR      NZ,MC_FNEG
        LD      DE,(V_FR)
        OR      A
        SBC     HL,DE
        JR      NC,MC_IST
        LD      HL,0
        JR      MC_IST
MC_FNEG:
        LD      DE,(V_FR)
        ADD     HL,DE
        BIT     7,H
        JR      NZ,MC_IST
        LD      HL,0
        JR      MC_IST
MC_ILEFT:
        LD      DE,(V_ACC)
        OR      A
        SBC     HL,DE
        LD      DE,(V_NMAX)
        CALL    SCMP
        JR      NC,MC_IST               ; HL >= -max
        LD      HL,(V_NMAX)
        JR      MC_IST
MC_IRIGHT:
        LD      DE,(V_ACC)
        ADD     HL,DE
        LD      DE,(V_MAX)
        CALL    SCMP
        JR      C,MC_IST                ; HL < max
        LD      HL,(V_MAX)
MC_IST: LD      (CVXL),HL
MC_POS:
        LD      HL,(CXL)
        LD      DE,(CVXL)
        ADD     HL,DE
        BIT     7,D
        JR      NZ,MC_NEGV
        JR      C,MC_RIGHT              ; wrapped past 65535
        LD      A,H
        CP      241
        JR      C,MC_STORE
MC_RIGHT:
        LD      HL,$F000
        LD      DE,0
        LD      (CVXL),DE
        JR      MC_STORE
MC_NEGV:
        JR      C,MC_STORE              ; carry = result still >= 0
        LD      HL,0
        LD      DE,0
        LD      (CVXL),DE
MC_STORE:
        LD      (CXL),HL
        RET

; SCMP: signed 16-bit compare, carry set if HL < DE (HL, DE kept)
SCMP:
        PUSH    HL
        PUSH    DE
        LD      A,H
        XOR     $80
        LD      H,A
        LD      A,D
        XOR     $80
        LD      D,A
        OR      A
        SBC     HL,DE
        POP     DE
        POP     HL
        RET

; YDISP: A = logical top y -> A = sprite attribute Y (normal: y-1, upside down: 207-y)
YDISP:
        LD      B,A
        LD      A,(UDON)
        OR      A
        LD      A,B
        JR      NZ,YD1
        DEC     A
        LD      B,A
        LD      A,(QSPR)
        LD      C,A
        LD      A,B
        SUB     C                       ; quake: the picture scrolls up by QSPR lines, the sprites with it
        RET
YD1:    LD      A,207
        SUB     B
        RET

; cart sprites into the shadow table
CART_SPRITES:
        LD      A,CARTY
        CALL    YDISP
        LD      C,A
        LD      A,(CXH)
        LD      B,A
        LD      HL,SPRSH
        LD      (HL),C
        INC     HL
        LD      (HL),B
        INC     HL
        LD      (HL),8
        INC     HL
        LD      (HL),0
        INC     HL
        LD      (HL),C
        INC     HL
        LD      (HL),B
        INC     HL
        LD      (HL),12
        INC     HL
        LD      (HL),0
        RET

; ---- falling objects ----
; object (16 bytes): +0 active, +1 x0, +2 y frac, +3 y, +4 phase lo, +5 phase hi,
;                    +6 colour, +7 shape, +8 morph timer, +9 current x
CLEAR_OBJS:
        XOR     A
        LD      (SPKT),A                ; no glitter
        LD      HL,OBJ
        LD      DE,OBJ+1
        LD      BC,63
        LD      (HL),0
        LDIR
        RET

; SPAWN_OBJ: create a new object when a slot below LV_MAXOBJ is free
SPAWN_OBJ:
        LD      IX,OBJ
        LD      A,(LV_MAXOBJ)
        LD      B,A
        LD      C,0                     ; slot number
SO1:    LD      A,(IX+0)
        OR      A
        JR      Z,SO_FREE
        LD      DE,16
        ADD     IX,DE
        INC     C
        DJNZ    SO1
        RET
SO_FREE:
        LD      A,C
        LD      (TMPK),A
        LD      (IX+0),1
        LD      (IX+2),0
        LD      A,HUDH
        LD      B,A
        LD      A,(UDON)
        OR      A
        LD      A,B
        JR      Z,SO_Y
        XOR     A                       ; upside down: rise from just below the bottom edge
SO_Y:   LD      (IX+3),A
        LD      (IX+4),0
        LD      (IX+5),0
        LD      A,(LV_SH)
        LD      (IX+10),A               ; amplitude shift of this star (path 1: varies per star)
        LD      (IX+11),0               ; 1 = swings the other way
        LD      A,(LV_PATH)
        CP      1
        JR      NZ,SO_NOSW
        CALL    RAND8                   ; sine path: each star gets its own amplitude and direction
        LD      B,A
        RLCA
        AND     1
        LD      (IX+11),A               ; bit 7: swings the other way
        LD      A,B
        AND     3
        LD      C,A                     ; 0: bigger (1 in 4), 1/2: as the level says, 3: smaller (1 in 4)
        LD      A,(LV_SH)
        DEC     C
        JR      Z,SO_SWOK
        DEC     C
        JR      Z,SO_SWOK
        DEC     C
        JR      Z,SO_SWSM
        CP      2                       ; bigger: shift one less, but at least 1
        JR      C,SO_SWOK
        DEC     A
        JR      SO_SWOK
SO_SWSM: INC    A
SO_SWOK: LD     (IX+10),A
SO_NOSW:
        LD      A,(LV_MORPHP)
        OR      A
        JR      Z,SO_M0
        CALL    RANDRANGE               ; random phase so arrival colour is not predictable
        INC     A
SO_M0:  LD      (IX+8),A
        ; shape / colour
        LD      (IX+7),0
        LD      (IX+6),0
        LD      A,(LV_BOMBP)
        OR      A
        JR      Z,SO_STAR
        LD      C,A
        CALL    RAND8
        CP      C
        JR      NC,SO_STAR
        LD      (IX+7),1
        LD      (IX+6),3
        JR      SO_POS
SO_STAR:
        LD      A,(LV_RULE)
        CP      2
        JR      Z,SO_R2
        CP      3
        JR      NZ,SO_POS
        CALL    RAND8                   ; rule 3: yellow or red
        AND     1
        JR      Z,SO_POS
        LD      (IX+6),3
        JR      SO_POS
SO_R2:  CALL    RAND8                   ; rule 2: good colour 50%, else another
        LD      B,A
        LD      A,(LV_GOOD)
        BIT     0,B
        JR      NZ,SO_R2B
        LD      (IX+6),A
        JR      SO_POS
SO_R2B: INC     A
        BIT     1,B
        JR      Z,SO_R2C
        INC     A
SO_R2C: CP      3
        JR      C,SO_R2D
        SUB     3
SO_R2D: LD      (IX+6),A
SO_POS:
        ; x0 range: [max(margin,cart-reach) .. min(240-margin,cart+reach)]
        LD      A,(CXH)
        LD      L,A
        LD      H,0
        LD      A,(LV_REACH)
        LD      E,A
        LD      D,0
        OR      A
        SBC     HL,DE                   ; cart - reach
        LD      A,(LV_MARGIN)
        LD      B,A                     ; B = margin
        BIT     7,H
        JR      NZ,SO_LO_M
        LD      A,L
        CP      B
        JR      NC,SO_LO_OK
SO_LO_M:
        LD      A,B
SO_LO_OK:
        LD      C,A                     ; C = lo
        LD      A,(CXH)
        LD      L,A
        LD      H,0
        LD      A,(LV_REACH)
        LD      E,A
        LD      D,0
        ADD     HL,DE                   ; cart + reach
        LD      A,240
        SUB     B                       ; limit = 240-margin
        LD      D,A
        LD      A,H
        OR      A
        JR      NZ,SO_HI_L
        LD      A,L
        CP      D
        JR      C,SO_HI_OK
SO_HI_L:
        LD      A,D
SO_HI_OK:                               ; A = hi
        CP      C
        JR      NC,SO_RANGE
        LD      A,C
SO_RANGE:
        SUB     C
        INC     A                       ; n = hi-lo+1
        JR      NZ,SO_RR
        DEC     A
SO_RR:  PUSH    BC
        CALL    RANDRANGE
        POP     BC
        ADD     A,C
        LD      (IX+1),A
        LD      (IX+9),A
        ; colour table of this object's sprite
        LD      A,(TMPK)
        ADD     A,6
        LD      B,(IX+7)
        LD      C,(IX+6)
        CALL    SETSPRCOL
        LD      A,(TMPK)                ; = 6+k
        SUB     4
        LD      B,0
        LD      C,4                     ; white core of the star
        JP      SETSPRCOL

; UPDATE_OBJS: move, morph, collide and write the sprite shadow
UPDATE_OBJS:
        LD      IX,OBJ
        LD      B,4
        LD      C,0
UO_LP:  PUSH    BC
        LD      A,(IX+0)
        OR      A
        JP      Z,UO_HIDE
        ; y += speed
        LD      HL,(LV_SPD)
        LD      E,(IX+2)
        LD      D,(IX+3)
        ADD     HL,DE
        LD      (IX+2),L
        LD      (IX+3),H
        ; phase += rate
        LD      L,(IX+4)
        LD      H,(IX+5)
        LD      DE,(LV_RATE)
        ADD     HL,DE
        LD      (IX+4),L
        LD      (IX+5),H
        ; path value
        LD      A,(LV_PATH)
        OR      A
        JR      Z,UO_P0
        LD      A,H                     ; phase high byte
        LD      D,A
        LD      A,(LV_PATH)
        CP      1
        JR      NZ,UO_TRI
        LD      HL,SINE
        LD      E,D
        LD      D,0
        ADD     HL,DE
        LD      A,(HL)
        JR      UO_SH
UO_TRI: LD      A,D
        ADD     A,64
        BIT     7,A
        JR      Z,UO_T1
        CPL                             ; 255-q
UO_T1:  AND     $7F
        SUB     64
UO_SH:  LD      B,A
        LD      A,(IX+10)
        OR      A
        LD      C,A
        LD      A,B
        JR      Z,UO_X
UO_SL:  SRA     A
        DEC     C
        JR      NZ,UO_SL
        JR      UO_X
UO_P0:  XOR     A
UO_X:   LD      B,A
        LD      A,(IX+11)
        OR      A
        LD      A,B
        JR      Z,UO_X2
        NEG                             ; this star swings the other way
UO_X2:  ADD     A,(IX+1)
        LD      (IX+9),A
        ; morph
        LD      A,(LV_MORPHP)
        OR      A
        JR      Z,UO_NOMORPH
        DEC     (IX+8)
        JR      NZ,UO_NOMORPH
        LD      (IX+8),A
        LD      A,(LV_MMODE)
        CP      1
        LD      A,(IX+6)
        JR      NZ,UO_M2
        XOR     3
        JR      UO_MSET
UO_M2:  INC     A
        CP      3
        JR      C,UO_MSET
        XOR     A
UO_MSET:
        LD      (IX+6),A
        POP     BC
        PUSH    BC
        LD      A,C
        ADD     A,6
        LD      B,(IX+7)
        LD      C,(IX+6)
        CALL    SETSPRCOL
UO_NOMORPH:
        ; collision with the cart
        LD      A,(IX+3)
        SUB     CARTY-11
        CP      18
        JR      NC,UO_NOHIT
        LD      A,(IX+9)
        LD      B,A
        LD      A,(CXH)
        LD      C,A
        LD      A,B
        SUB     C
        ADD     A,11
        CP      23
        JR      NC,UO_NOHIT
        ; caught: good?
        LD      A,(IX+7)
        OR      A
        JR      NZ,UO_BAD
        LD      A,(LV_GOOD)
        CP      (IX+6)
        JR      NZ,UO_BAD
        LD      A,(GOT)
        INC     A
        LD      (GOT),A
        LD      A,SFX_CATCH
        CALL    SFX_PLAY
        LD      A,(HUDDIRTY)
        OR      2
        LD      (HUDDIRTY),A
        LD      A,(IX+9)
        ADD     A,8
        LD      B,A
        LD      A,(IX+3)
        ADD     A,8
        LD      C,A
        CALL    SPARK_SPAWN             ; glitter where the star was caught
        JR      UO_KILL
UO_BAD:
        LD      A,(TIMELEFT)
        SUB     5
        JR      NC,UO_B1
        XOR     A
UO_B1:  LD      (TIMELEFT),A
        LD      A,(IX+7)
        OR      A
        LD      A,SFX_BAD
        JR      Z,UO_BS
        LD      A,SFX_BOMB
UO_BS:  CALL    SFX_PLAY
        LD      A,6
        LD      (FLASHT),A
        LD      A,3
        CALL    SET_BORDER
        LD      A,(HUDDIRTY)
        OR      1
        LD      (HUDDIRTY),A
UO_KILL:
        CALL    STAR_GONE
        LD      (IX+0),0
        JR      UO_HIDE
UO_NOHIT:
        LD      A,(UDON)
        OR      A
        LD      A,206
        JR      Z,UO_LIM
        LD      A,197                   ; upside down: gone before it reaches the HUD
UO_LIM: LD      B,A
        LD      A,(IX+3)
        CP      B
        JR      C,UO_SHOW
        LD      (IX+0),0
        JR      UO_HIDE
UO_SHOW:
        ; sprite attribute: Y, X, pattern, 0
        POP     BC
        PUSH    BC
        LD      A,C
        ADD     A,6
        CALL    SHADOW_PTR              ; HL = SPRSH + A*4  (star / bomb body)
        PUSH    HL
        LD      A,(IX+3)
        CALL    YDISP
        POP     HL
        LD      (HL),A
        INC     HL
        LD      A,(IX+9)
        LD      (HL),A
        INC     HL
        LD      A,(IX+7)
        ADD     A,A
        ADD     A,A
        LD      (HL),A
        POP     BC
        PUSH    BC
        LD      A,C
        ADD     A,2
        CALL    SHADOW_PTR              ; the core sprite (stars only)
        LD      A,(IX+7)
        OR      A
        JR      NZ,UO_NOCORE
        PUSH    HL
        LD      A,(IX+3)
        CALL    YDISP
        POP     HL
        LD      (HL),A
        INC     HL
        LD      A,(IX+9)
        LD      (HL),A
        INC     HL
        LD      (HL),16                 ; pattern 4 = small star
        JR      UO_NEXT
UO_NOCORE:
        LD      (HL),HIDEY
        JR      UO_NEXT
UO_HIDE:
        POP     BC
        PUSH    BC
        LD      A,C
        ADD     A,6
        CALL    SHADOW_PTR
        LD      (HL),HIDEY
        POP     BC
        PUSH    BC
        LD      A,C
        ADD     A,2
        CALL    SHADOW_PTR
        LD      (HL),HIDEY
UO_NEXT:
        POP     BC
        INC     C
        LD      DE,16
        ADD     IX,DE
        DEC     B
        JP      NZ,UO_LP
        RET

; ---- glitter: six sparks fly out of a caught star, fall a little and shrink (sprite planes 10..15) ----
SPK_DIRS:                               ; vx, vy per spark (8.8 fixed point, pixels per frame)
        DW      $0190,$FF40, $00B0,$FEC0, $FF50,$FEC0, $FE70,$FF40, $0100,$FFE0, $FF00,$FFE0
; SPARK_SPAWN: B = centre x, C = centre y
SPARK_SPAWN:
        LD      IY,SPKD
        LD      HL,SPK_DIRS
        LD      E,6
SPS1:   LD      (IY+0),0
        LD      (IY+1),B
        LD      (IY+2),0
        LD      (IY+3),C
        LD      A,(HL)
        LD      (IY+4),A
        INC     HL
        LD      A,(HL)
        LD      (IY+5),A
        INC     HL
        LD      A,(HL)
        LD      (IY+6),A
        INC     HL
        LD      A,(HL)
        LD      (IY+7),A
        INC     HL
        PUSH    BC
        LD      BC,8
        ADD     IY,BC
        POP     BC
        DEC     E
        JR      NZ,SPS1
        LD      A,1
        LD      (SPKT),A
        RET
; SPARK_COLS: sprite colours of planes 10..15 (white, yellow, white, ...) -- once per level
SPARK_COLS:
        LD      A,10
SPC1:   PUSH    AF
        LD      B,0
        LD      C,4                     ; white
        BIT     0,A
        JR      Z,SPC2
        LD      C,0                     ; yellow
SPC2:   CALL    SETSPRCOL
        POP     AF
        INC     A
        CP      16
        JR      NZ,SPC1
        RET
; SPARK_UPDATE: once per frame
SPARK_UPDATE:
        LD      A,(SPKT)
        OR      A
        RET     Z
        INC     A
        LD      (SPKT),A
        CP      20
        JP      NC,SPK_END
        LD      B,20                    ; big, then smaller, then a dot
        CP      6
        JR      C,SPU0
        LD      B,24
        CP      12
        JR      C,SPU0
        LD      B,28
SPU0:   LD      A,B
        LD      (SPKP),A
        LD      IX,SPKD
        LD      IY,SPRSH+40
        LD      B,6
SPU1:   PUSH    BC
        LD      L,(IX+0)
        LD      H,(IX+1)
        LD      E,(IX+4)
        LD      D,(IX+5)
        ADD     HL,DE
        LD      (IX+0),L
        LD      (IX+1),H
        LD      B,H                     ; B = centre x
        LD      L,(IX+2)
        LD      H,(IX+3)
        LD      E,(IX+6)
        LD      D,(IX+7)
        ADD     HL,DE
        LD      (IX+2),L
        LD      (IX+3),H
        LD      C,H                     ; C = centre y
        LD      HL,$0030                ; gravity
        ADD     HL,DE
        LD      (IX+6),L
        LD      (IX+7),H
        LD      A,B
        CP      8
        JP      C,SPU_H
        CP      248
        JP      NC,SPU_H
        LD      A,C
        CP      8
        JP      C,SPU_H
        CP      206
        JP      NC,SPU_H
        SUB     8
        CALL    YDISP                   ; (keeps C, changes B)
        LD      (IY+0),A
        LD      A,(IX+1)
        SUB     8
        LD      (IY+1),A
        LD      A,(SPKP)
        LD      (IY+2),A
        LD      (IY+3),0
        JR      SPU_N
SPU_H:  LD      (IY+0),HIDEY
SPU_N:  LD      BC,8
        ADD     IX,BC
        LD      BC,4
        ADD     IY,BC
        POP     BC
        DJNZ    SPU1
        RET
SPK_END:                                ; done: planes 10..15 back to "no more sprites"
        XOR     A
        LD      (SPKT),A
        LD      HL,SPRSH+40
        LD      B,6
        LD      DE,4
SPE1:   LD      (HL),216
        ADD     HL,DE
        DJNZ    SPE1
        RET

; STAR_GONE: a star was caught; on levels 20 and 21 that flips the controls (stars that fall past do not count)
STAR_GONE:
        LD      A,(IX+7)
        OR      A
        RET     NZ                      ; bombs do not count
        LD      A,(LV_FLAGS)
        AND     4
        RET     Z
        LD      A,(REVF)
        XOR     1
        LD      (REVF),A
        JP      SETUP_CART_COLS         ; yellow <-> red cart

SHADOW_PTR:                             ; A = sprite number -> HL = SPRSH + 4*A
        LD      L,A
        LD      H,0
        ADD     HL,HL
        ADD     HL,HL
        LD      DE,SPRSH
        ADD     HL,DE
        RET

; ---- HUD ----
HUD_DRAW:
        LD      A,0
        LD      (FX),A
        LD      (FY),A
        LD      (FC),A
        LD      (FW),A
        LD      A,HUDH
        LD      (FH),A
        CALL    FILL
        LD      A,1
        LD      (TSC),A
        LD      A,2
        LD      (TY),A
        LD      A,1
        CALL    SETFG
        LD      A,4
        LD      (TX),A
        LD      HL,TXT_TIME
        CALL    PRINT
        LD      A,(TIMELEFT)
        LD      B,A
        LD      A,5
        CP      B
        LD      A,1
        JR      C,HD_T1
        LD      A,3                     ; last 5 seconds red
HD_T1:  CALL    SETFG
        LD      A,40
        LD      (TX),A
        LD      A,(TIMELEFT)
        CALL    PRINTNUM
        LD      A,1
        CALL    SETFG
        LD      A,92
        LD      (TX),A
        LD      HL,TXT_STARS
        CALL    PRINT
        LD      A,(TX)
        LD      (HUDXG),A
        LD      A,2
        CALL    SETFG
        LD      A,(GOT)
        CALL    PRINTNUM
        LD      A,1
        CALL    SETFG
        LD      HL,TXT_SLASH
        CALL    PRINT
        LD      A,(LV_N)
        CALL    PRINTNUM
        LD      A,1
        CALL    SETFG
        LD      A,196
        LD      (TX),A
        LD      HL,TXT_LIVES
        CALL    PRINT
        LD      A,4
        CALL    SETFG
        LD      A,(LIVES)
        ADD     A,'0'
        LD      HL,NUMBUF
        LD      (HL),A
        INC     HL
        LD      (HL),0
        LD      HL,NUMBUF
        JP      PRINT
; HUD_UPDATE: HUDDIRTY bit 0 = time changed, bit 1 = stars changed; only that field is redrawn
HUD_UPDATE:
        LD      A,(HUDDIRTY)
        PUSH    AF
        XOR     A
        LD      (HUDDIRTY),A
        POP     AF
        PUSH    AF
        BIT     0,A
        CALL    NZ,HUD_TIME
        POP     AF
        BIT     1,A
        RET     Z
HUD_GOT:
        LD      A,(HUDXG)
        LD      (FX),A
        LD      B,A
        LD      A,196
        SUB     B
        LD      (FW),A
        LD      A,STG
        LD      (FY),A
        XOR     A
        LD      (FC),A
        LD      A,HUDH
        LD      (FH),A
        CALL    FILL
        LD      A,1
        LD      (TSC),A
        LD      A,STG+2
        LD      (TY),A
        LD      A,(HUDXG)
        LD      (TX),A
        LD      A,2
        CALL    SETFG
        LD      A,(GOT)
        CALL    PRINTNUM
        LD      A,1
        CALL    SETFG
        LD      HL,TXT_SLASH
        CALL    PRINT
        LD      A,(LV_N)
        CALL    PRINTNUM
        JP      HUD_COPY
HUD_TIME:
        LD      A,40
        LD      (FX),A
        LD      A,52
        LD      (FW),A
        LD      A,STG
        LD      (FY),A
        XOR     A
        LD      (FC),A
        LD      A,HUDH
        LD      (FH),A
        CALL    FILL
        LD      A,1
        LD      (TSC),A
        LD      A,STG+2
        LD      (TY),A
        LD      A,(TIMELEFT)
        LD      B,A
        LD      A,5
        CP      B
        LD      A,1
        JR      C,HT1
        LD      A,3                     ; last 5 seconds red
HT1:    CALL    SETFG
        LD      A,40
        LD      (TX),A
        LD      A,(TIMELEFT)
        CALL    PRINTNUM
; HUD_COPY: the field (FX, FW) from the hidden lines up into the HUD, one fast HMMM copy
HUD_COPY:
        CALL    WAIT_CE
        LD      A,32
        OUT     ($99),A
        LD      A,$91
        OUT     ($99),A
        LD      C,$9B
        LD      A,(FX)
        OUT     (C),A
        XOR     A
        OUT     (C),A                   ; source x
        LD      A,STG
        OUT     (C),A
        XOR     A
        OUT     (C),A                   ; source y
        LD      A,(FX)
        OUT     (C),A
        XOR     A
        OUT     (C),A                   ; destination x
        OUT     (C),A
        OUT     (C),A                   ; destination y = 0
        LD      A,(FW)
        OUT     (C),A
        XOR     A
        OUT     (C),A
        LD      A,HUDH
        OUT     (C),A
        XOR     A
        OUT     (C),A
        OUT     (C),A                   ; colour (unused)
        OUT     (C),A                   ; argument
        LD      A,$D0
        OUT     (C),A                   ; HMMM
        RET
TXT_TIME:  DB   "TIME",0
TXT_STARS: DB   "STARS ",0
TXT_SLASH: DB   "/",0
TXT_LIVES: DB   "LIVES ",0

; ---- panel with two centred lines (on top of whatever is on screen) ----
; HL = line 1, DE = line 2 (may be an empty string)
PANEL:
        PUSH    DE
        PUSH    HL
        LD      B,8
        LD      C,78
        LD      D,240
        LD      E,52
        LD      A,1
        CALL    FILLR
        LD      B,10
        LD      C,80
        LD      D,236
        LD      E,48
        LD      A,8
        CALL    FILLR
        LD      A,2
        LD      (TSC),A
        LD      A,86
        LD      (TY),A
        POP     HL
        LD      A,2
        CALL    PRINT_CENTER_SH
        LD      A,1
        LD      (TSC),A
        LD      A,112
        LD      (TY),A
        POP     HL
        LD      A,1
        JP      PRINT_CENTER_SH

; ---- waiting helpers ----
; WAIT_FRAMES: BC frames (sound keeps running)
WAIT_FRAMES:
        PUSH    BC
        CALL    WAITVB
        CALL    SOUND_UPDATE
        POP     BC
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,WAIT_FRAMES
        RET

WAIT_FIRE:
WF1:    CALL    WAITVB
        CALL    ST_ANIM
        CALL    SOUND_UPDATE
        CALL    RAND8
        CALL    READ_FIRE
        OR      A
        JR      NZ,WF1
WF2:    CALL    WAITVB
        CALL    ST_ANIM
        CALL    MUSIC_UPDATE
        CALL    SOUND_UPDATE
        CALL    RAND8
        CALL    READ_FIRE
        OR      A
        JR      Z,WF2
        JP      SFX_STOP                ; an effect still sounding (game over tones, ...) stops with the fire button

; WAIT_FIRE_T: like WAIT_FIRE for the title, but A = 1 after 30 s without fire (-> demo), A = 0 when fire pressed
WAIT_FIRE_T:
WT1:    CALL    WAITVB
        CALL    SOUND_UPDATE
        CALL    RAND8
        CALL    READ_FIRE
        OR      A
        JR      NZ,WT1
        LD      (ATIDLE),A
        LD      (ATSEC),A
WT2:    CALL    WAITVB
        CALL    SOUND_UPDATE
        CALL    RAND8
        CALL    READ_FIRE
        OR      A
        JR      NZ,WT_FIRE
        LD      A,3
        CALL    SNSMAT                  ; "D"
        DI
        BIT     1,A
        JR      NZ,WT4
        CALL    MODEL_SHOW
        LD      A,3
        RET
WT4:    CALL    MENU_DIR
        JR      Z,WT_IDLE
        LD      A,(SEL)
        XOR     1
        LD      (SEL),A
        CALL    DRAW_MENU
        XOR     A
        LD      (ATIDLE),A
        LD      (ATSEC),A
        JR      WT2
WT_IDLE:
        LD      A,(ATIDLE)
        INC     A
        LD      B,A
        LD      A,(HZLIM)
        CP      B
        JR      NZ,WT3
        LD      A,(ATSEC)
        INC     A
        LD      (ATSEC),A
        CP      30
        JR      NC,WT_TO
        LD      B,0
WT3:    LD      A,B
        LD      (ATIDLE),A
        JR      WT2
WT_TO:  LD      A,1
        RET
WT_FIRE:
        LD      A,(SEL)
        ADD     A,A                     ; 0 = START, 2 = PASSWORD
        RET

; MENU_DIR: Z = no new up/down press, NZ = cursor up or down (keyboard or joystick 1) just pressed
MENU_DIR:
        XOR     A
        CALL    GTSTCK
        PUSH    AF
        LD      A,1
        CALL    GTSTCK
        POP     BC
        DI
        LD      C,A                     ; C = joystick, B = keyboard
        LD      D,0
        LD      A,B
        CP      1
        JR      Z,MD1
        CP      5
        JR      Z,MD1
        LD      A,C
        CP      1
        JR      Z,MD1
        CP      5
        JR      NZ,MD4
MD1:    LD      D,1
MD4:    LD      A,(MNUP)
        LD      E,A
        LD      A,D
        LD      (MNUP),A
        CP      E
        RET     Z
        OR      A
        RET

; DRAW_MENU: START / PASSWORD, the selected one in yellow
DRAW_MENU:
        LD      A,1
        LD      (TSC),A
        LD      A,178
        LD      (TY),A
        LD      HL,TXT_MS
        LD      A,(SEL)
        OR      A
        LD      A,12
        JR      NZ,DM1
        LD      A,15
DM1:    CALL    PRINT_CENTER_SH
        LD      A,194
        LD      (TY),A
        LD      HL,TXT_MP
        LD      A,(SEL)
        OR      A
        LD      A,12
        JR      Z,DM2
        LD      A,15
DM2:    JP      PRINT_CENTER_SH

; PANEL_PW: GAME OVER with the code of the level that was lost (PWBUF)
PANEL_PW:
        LD      HL,TXT_GO1
        LD      DE,TXT_EMPTY
        CALL    PANEL
        LD      HL,TXT_PWL
        LD      DE,PWSHOW
        LD      BC,9
        LDIR
        LD      HL,PWBUF
        LD      BC,9
        LDIR
        LD      A,1
        LD      (TSC),A
        LD      A,107
        LD      (TY),A
        LD      HL,PWSHOW
        LD      A,2
        CALL    PRINT_CENTER_SH
        LD      A,118
        LD      (TY),A
        LD      HL,TXT_PRESS
        LD      A,1
        JP      PRINT_CENTER_SH

; ATT_AI: demo steering -> DIRV. Follows the lowest good star above the cart, wanders when there is none.
; Returns A <> 0 when fire is pressed.
ATT_AI:
        CALL    READ_FIRE
        OR      A
        RET     NZ
        LD      IX,OBJ
        LD      B,4
        LD      C,0                     ; best y (0 = none)
        LD      H,0                     ; best x
AI1:    LD      A,(IX+0)
        OR      A
        JR      Z,AI3
        LD      A,(IX+7)
        OR      A
        JR      NZ,AI3                  ; bomb
        LD      A,(LV_GOOD)
        CP      (IX+6)
        JR      NZ,AI3                  ; wrong colour right now
        LD      A,(IX+3)
        CP      CARTY
        JR      NC,AI3                  ; already past the cart
        CP      C
        JR      C,AI3
        LD      C,A
        LD      H,(IX+9)
AI3:    LD      DE,16
        ADD     IX,DE
        DJNZ    AI1
        LD      A,C
        OR      A
        JR      Z,AI_WAN
        LD      A,(CXH)
        LD      C,A
        LD      A,H
        SUB     C
        LD      B,A
        ADD     A,5
        CP      11
        JR      C,AI_STOP               ; within 5 pixels: stand still
        BIT     7,B
        LD      A,2
        JR      Z,AI_SET
        LD      A,1
AI_SET: LD      (DIRV),A
        XOR     A
        RET
AI_STOP:
        XOR     A
        LD      (DIRV),A
        RET
AI_WAN: LD      A,(ATWT)
        OR      A
        JR      NZ,AI_W1
        LD      A,45
        CALL    RANDRANGE
        ADD     A,15
        LD      (ATWT),A
        LD      A,3
        CALL    RANDRANGE               ; 0 none, 1 left, 2 right
        LD      (ATWD),A
        JR      AI_W2
AI_W1:  DEC     A
        LD      (ATWT),A
AI_W2:  LD      A,(ATWD)
        LD      (DIRV),A
        XOR     A
        RET

; ---- spacequake ----
; QRND: A = amplitude -> A = random -amp..+amp
QRND:
        PUSH    AF
        ADD     A,A
        INC     A
        CALL    RANDRANGE
        POP     BC
        SUB     B
        RET
; QUAKE_STEP: every 3 frames (50 Hz) / 4 frames (60 Hz) a new random shake. The vertical shake (+-2q lines) goes through the
; vertical scroll register R#23, NOT through R#18: the display adjust of R#18 moves the frame interrupt, which made the tune
; run uneven on real hardware. R#18 only does the horizontal shake (+-q). The sprites move along with the scroll (YDISP /
; QSPR), the rows below the picture are black (CLR_BELOW). The cart is pushed +-q px. Runs in DI right after the frame interrupt.
QUAKE_STEP:
        LD      A,(LV_QUAKE)
        OR      A
        RET     Z
        LD      A,(QKT)
        DEC     A
        LD      (QKT),A
        RET     NZ
        LD      A,(HZLIM)
        CP      60
        LD      A,3
        JR      NZ,QN1
        INC     A
QN1:    LD      (QKT),A
        LD      A,(LV_QUAKE)
        ADD     A,A
        CALL    QRND                    ; vertical scroll -2q..+2q
        LD      (QSPR),A
        LD      B,A
        LD      C,23
        CALL    VDPW
        LD      A,(LV_QUAKE)
        CALL    QRND                    ; horizontal offset -q..+q
        LD      B,A
        LD      A,(ADJ0)
        ADD     A,B
        AND     15
        LD      B,A
        LD      A,(ADJ0)
        AND     $F0
        OR      B
        LD      B,A
        LD      C,18
        CALL    VDPW
        LD      A,(LV_QUAKE)
        CALL    QRND                    ; push the cart -q..+q
QK_PUSH:
        LD      B,A
        LD      A,(CXH)
        BIT     7,B
        JR      NZ,QK_NEG
        ADD     A,B
        JR      C,QK_HI
        CP      241
        JR      C,QK_ST
QK_HI:  LD      A,240
        JR      QK_ST
QK_NEG: ADD     A,B
        JR      C,QK_ST
        XOR     A
QK_ST:  LD      (CXH),A
        RET

; CLR_BELOW: rows 212..255 of page 0 black (the scroll shows them)
CLR_BELOW:
        XOR     A
        LD      (FX),A
        LD      (FW),A
        LD      (FC),A
        LD      A,212
        LD      (FY),A
        LD      A,44
        LD      (FH),A
        JP      FILL

; QUAKE_END: R#18 back to the value found at start-up
QUAKE_END:
        XOR     A
        LD      (QSPR),A
        LD      B,A
        LD      C,23
        CALL    VDPW
        LD      A,(ADJ0)
        LD      B,A
        LD      C,18
        JP      VDPW

; ---- level data ----
LOAD_LEVEL:
        LD      HL,LEVELS
        LD      A,(LEVEL)
        OR      A
        JR      Z,LL2
        LD      DE,LV_SIZE
LL1:    ADD     HL,DE
        DEC     A
        JR      NZ,LL1
LL2:    LD      DE,LV
        LD      BC,LV_SIZE
        LDIR
        ; fall through: adjust the per-frame values for the screen frequency

; LEVEL_ADJ: the game was tuned at 60 frames/s. At 50 frames/s every per-frame speed gets x1.2
; (accelerations x1.44) and every frame-count x1.2, so the game plays at the same real-time pace.
LEVEL_ADJ:
        LD      A,(HZLIM)
        CP      60
        JR      Z,LA60
        LD      HL,LEVELS50
        LD      A,(LEVEL)
        OR      A
        JR      Z,LA2
        LD      DE,6
LA1:    ADD     HL,DE
        DEC     A
        JR      NZ,LA1
LA2:    LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (LV_SPD),DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (LV_RATE),DE
        LD      A,(HL)
        LD      (LV_SINT),A
        INC     HL
        LD      A,(HL)
        LD      (LV_MORPHP),A
        LD      HL,$0399                ; 3.6 px/frame
        LD      (V_CS),HL
        LD      HL,$FC67
        LD      (V_NCS),HL
        LD      HL,$0051                ; ice acceleration x1.44
        LD      (V_ACC),HL
        LD      HL,$002E                ; ice friction x1.44
        LD      (V_FR),HL
        LD      HL,$04CD                ; ice top speed x1.2
        LD      (V_MAX),HL
        LD      HL,$FB33
        LD      (V_NMAX),HL
        LD      A,19
        LD      (V_SPR),A
        RET
LA60:   LD      HL,$0300
        LD      (V_CS),HL
        LD      HL,$FD00
        LD      (V_NCS),HL
        LD      HL,$0038
        LD      (V_ACC),HL
        LD      HL,$0020
        LD      (V_FR),HL
        LD      HL,$0400
        LD      (V_MAX),HL
        LD      HL,$FC00
        LD      (V_NMAX),HL
        LD      A,16
        LD      (V_SPR),A
        RET

; ---- mission screen ----
MISSION_SCREEN:
        LD      A,1
        LD      (STATE),A
        CALL    DISP_OFF
        LD      A,(LV_HUE)
        CALL    SETPAL_GAME
        CALL    SPR_HIDE_ALL
        CALL    CLS_BLACK
        ; frame
        LD      B,20
        LD      C,24
        LD      D,216
        LD      E,164
        LD      A,6
        CALL    FILLR
        LD      B,22
        LD      C,26
        LD      D,212
        LD      E,160
        LD      A,8
        CALL    FILLR
        ; LEVEL n (scale 2)
        LD      A,2
        LD      (TSC),A
        LD      A,34
        LD      (TY),A
        LD      HL,TXT_LEVEL
        LD      DE,TXT_EMPTY
        LD      A,(LEVEL)
        INC     A
        CALL    MLINE
        ; CATCH n STARS
        LD      A,1
        LD      (TSC),A
        LD      A,66
        LD      (TY),A
        LD      HL,TXT_CATCH
        LD      DE,TXT_STARS2
        LD      A,(LV_N)
        CALL    MLINE
        ; IN n SECONDS
        LD      A,78
        LD      (TY),A
        LD      HL,TXT_IN
        LD      DE,TXT_SEC
        LD      A,(LV_TIME)
        CALL    MLINE
        ; rule lines
        LD      A,102
        LD      (TY),A
        LD      HL,(LV_T1)
        LD      A,5
        CALL    PRINT_CENTER_SH
        LD      A,114
        LD      (TY),A
        LD      HL,(LV_T2)
        LD      A,5
        CALL    PRINT_CENTER_SH
        ; icons: good body (plane 2) and bad body (plane 3); white cores on planes 0 and 1
        LD      A,(LV_GOOD)
        LD      C,A
        LD      B,0
        LD      A,2
        CALL    SETSPRCOL
        LD      A,(LV_BADCOL)
        CP      255
        JR      Z,MS_NOBAD
        LD      C,A
        LD      A,(LV_BADSH)
        LD      B,A
        LD      A,3
        CALL    SETSPRCOL
MS_NOBAD:
        LD      B,0
        LD      C,4
        XOR     A
        CALL    SETSPRCOL               ; core colour tables: white
        LD      B,0
        LD      C,4
        LD      A,1
        CALL    SETSPRCOL
        CALL    SPR_INIT_ICONS
        ; labels
        LD      A,1
        LD      (TSC),A
        LD      A,164
        LD      (TY),A
        LD      A,4
        CALL    SETFG
        LD      A,(LV_BADCOL)
        CP      255
        LD      A,96
        JR      NZ,MS_L1
        LD      A,116
MS_L1:  LD      (TX),A
        LD      HL,TXT_YES
        CALL    PRINT
        LD      A,(LV_BADCOL)
        CP      255
        JR      Z,MS_L2
        LD      A,3
        CALL    SETFG
        LD      A,144
        LD      (TX),A
        LD      HL,TXT_NO
        CALL    PRINT
MS_L2:  LD      A,1
        LD      (TSC),A
        LD      A,196
        LD      (TY),A
        LD      HL,TXT_PRESS
        LD      A,1
        CALL    PRINT_CENTER_SH
        CALL    SPR_UPDATE
        CALL    DISP_ON
        CALL    MUSIC_START
        CALL    WAIT_FIRE
        CALL    MUSIC_STOP
        CALL    DISP_OFF
        CALL    SPR_HIDE_ALL
        RET
SPR_INIT_ICONS:
        CALL    SPR_HIDE_ALL_SHADOW
        LD      HL,SPRSH+4
        LD      (HL),HIDEY              ; plane 1 unused so far (216 would end the sprite list)
        LD      A,(LV_BADCOL)
        CP      255
        LD      A,120
        JR      Z,SII_1
        LD      A,100
SII_1:  LD      C,A                     ; x of the good icon
        LD      HL,SPRSH
        LD      (HL),146
        INC     HL
        LD      (HL),C
        INC     HL
        LD      (HL),16                 ; core of the good star (plane 0)
        LD      HL,SPRSH+8
        LD      (HL),146
        INC     HL
        LD      (HL),C
        INC     HL
        LD      (HL),0                  ; good star body (plane 2)
        LD      A,(LV_BADCOL)
        CP      255
        RET     Z
        LD      HL,SPRSH+12
        LD      (HL),146
        INC     HL
        LD      (HL),140
        INC     HL
        LD      A,(LV_BADSH)
        ADD     A,A
        ADD     A,A
        LD      (HL),A                  ; bad body (plane 3)
        LD      A,(LV_BADSH)
        OR      A
        RET     NZ                      ; a bomb has no core
        LD      HL,SPRSH+4
        LD      (HL),146
        INC     HL
        LD      (HL),140
        INC     HL
        LD      (HL),16                 ; core of the bad star (plane 1)
        RET
SPR_HIDE_ALL_SHADOW:
        LD      HL,SPRSH
        LD      B,16
SHS1:   LD      (HL),216
        INC     HL
        XOR     A
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        LD      (HL),A
        INC     HL
        DJNZ    SHS1
        RET
TXT_EMPTY: DB   0
TXT_LEVEL: DB   "LEVEL ",0
TXT_CATCH: DB   "CATCH ",0
TXT_STARS2: DB  " STARS",0
TXT_IN:    DB   "IN ",0
TXT_SEC:   DB   " SECONDS",0
TXT_YES:   DB   "YES",0
TXT_NO:    DB   "NO",0
TXT_PRESS: DB   "PRESS FIRE",0

; ---- small string builders for the mission lines ----
LINEBUF EQU     BUF+32
ADDSTR: LD      A,(HL)
        OR      A
        RET     Z
        INC     HL
        LD      (DE),A
        INC     DE
        JR      ADDSTR
ADDNUM: LD      B,0
AN1:    CP      10
        JR      C,AN2
        SUB     10
        INC     B
        JR      AN1
AN2:    LD      C,A
        LD      A,B
        OR      A
        JR      Z,AN3
        ADD     A,'0'
        LD      (DE),A
        INC     DE
AN3:    LD      A,C
        ADD     A,'0'
        LD      (DE),A
        INC     DE
        RET
; MLINE: HL = prefix, DE = suffix, A = number; centred on TY at scale TSC; number in yellow
MLINE:
        LD      (TSTR),HL
        LD      (MSUF),DE
        LD      (MNUM),A
        LD      DE,LINEBUF
        LD      HL,(TSTR)
        CALL    ADDSTR
        LD      A,(MNUM)
        CALL    ADDNUM
        LD      HL,(MSUF)
        CALL    ADDSTR
        XOR     A
        LD      (DE),A
        LD      HL,LINEBUF
        CALL    PC_X
        LD      A,1
        CALL    SETFG
        LD      HL,(TSTR)
        CALL    PRINT
        LD      A,2
        CALL    SETFG
        LD      DE,NUMBUF
        LD      A,(MNUM)
        CALL    ADDNUM
        XOR     A
        LD      (DE),A
        LD      HL,NUMBUF
        CALL    PRINT
        LD      A,1
        CALL    SETFG
        LD      HL,(MSUF)
        JP      PRINT

; ---- tunes (player in song.asm, module SG): the title tune loops, the win tune plays once ----
SONG_START:                             ; title tune
        LD      HL,SG.TITLE
        JR      SONG_GO
SONG_START_WIN:                         ; win tune
        LD      HL,SG.WIN
SONG_GO:
        CALL    SG.START
        XOR     A
        LD      (SONGDIV),A
        LD      A,1
        LD      (SONGON),A
        RET
SONG_STOP:
        XOR     A
        LD      (SONGON),A
        LD      E,$B8                   ; mixer for the game's sound effects
        LD      A,7
        CALL    PSGW
        LD      E,0                     ; all three channels silent, also in the demo (SND_QUIET leaves the tune alone there)
        LD      A,8
        CALL    PSGW
        LD      A,9
        CALL    PSGW
        LD      A,10
        JP      PSGW
SONG_UPDATE:
        LD      A,(SONGON)
        OR      A
        RET     Z
        LD      A,(SG.PLAYING)          ; the win tune ends by itself
        OR      A
        RET     Z
        LD      A,(HZLIM)
        CP      60
        JP      NZ,SG.TICK              ; 50 Hz: the player runs every frame
        LD      A,(SONGDIV)             ; 60 Hz: skip every 6th frame -> exactly 50 player ticks per second
        INC     A
        CP      6
        JR      C,SU6
        XOR     A
        LD      (SONGDIV),A
        RET
SU6:    LD      (SONGDIV),A
        JP      SG.TICK

; ---- the tune runs from the BIOS interrupt ----
; Interrupts are only enabled at the HALT of WAITVB and in the wait loop of WAIT_CE; the rest of the game runs in DI, so
; no VDP / PSG access pair can be cut in two. SONG_POLL (DI stretches without such a window) takes the tick when the frame
; flag is found set; whoever reads the flag first plays the tick.
; HOOK_INSTALL: chain KEYI_HOOK / TIMI_HOOK in front of the hooks that were there (once)
HOOK_INSTALL:
        XOR     A
        LD      (R15SH),A
        LD      HL,TIMI_HOOK
        LD      A,(H_TIMI+1)
        CP      L
        JR      NZ,HI1
        LD      A,(H_TIMI+2)
        CP      H
        RET     Z                       ; already installed
HI1:    LD      HL,H_KEYI
        LD      DE,OLDK
        LD      BC,5
        LDIR
        LD      A,$C9
        LD      (DE),A
        LD      HL,H_TIMI
        LD      DE,OLDT
        LD      BC,5
        LDIR
        LD      A,$C9
        LD      (DE),A
        LD      A,$C3
        LD      (H_KEYI),A
        LD      HL,KEYI_HOOK
        LD      (H_KEYI+1),HL
        LD      A,$C9
        LD      (H_KEYI+3),A
        LD      (H_KEYI+4),A
        LD      A,$C3
        LD      (H_TIMI),A
        LD      HL,TIMI_HOOK
        LD      (H_TIMI+1),HL
        LD      A,$C9
        LD      (H_TIMI+3),A
        LD      (H_TIMI+4),A
        RET

; H.KEYI: called by the BIOS interrupt routine before it reads VDP status register 0. When the interrupt came in a
; WAIT_CE window R#15 is 2: put it back to 0 (WAIT_CE sets it to 2 again).
KEYI_HOOK:
        PUSH    AF
        LD      A,(R15SH)
        OR      A
        JR      Z,KH1
        XOR     A
        OUT     ($99),A
        LD      A,$8F
        OUT     ($99),A
KH1:    POP     AF
        JP      OLDK

; H.TIMI: the frame (vertical blank) interrupt: one tick of the tune
TIMI_HOOK:
        PUSH    AF
        LD      A,(SONGON)
        OR      A
        JR      Z,TH9
        PUSH    BC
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
TH9:    POP     AF
        JP      OLDT
