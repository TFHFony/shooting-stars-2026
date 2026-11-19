; ============================================================
; sound.asm -- one-channel PSG effects, advanced once per frame
; note = frames, periodLo, periodHi, volume, noise(0=none); list ends with 0
; ============================================================
SFX_TABLE:
        DW      SFXD_CATCH,SFXD_BAD,SFXD_KICK,SFXD_WIN,SFXD_LOSE,SFXD_TICK,SFXD_OVER,SFXD_BOMB,SFXD_BIP,SFXD_LONG

SFXD_CATCH:                     ; bright "pling" with a decaying tail
        DB      2,$34,0,15,0
        DB      2,$26,0,15,0
        DB      3,$26,0,12,0
        DB      3,$26,0,9,0
        DB      3,$26,0,6,0
        DB      3,$26,0,3,0
        DB      0
SFXD_BAD:                       ; wrong star: low double buzz
        DB      6,$00,$03,15,0
        DB      2,$00,$03,0,0
        DB      9,$40,$03,15,0
        DB      0
SFXD_BOMB:                      ; bomb: long falling rumble with noise
        DB      4,$00,$06,15,$04
        DB      4,$40,$07,15,$0A
        DB      6,$80,$08,15,$12
        DB      8,$00,$0A,14,$1A
        DB      10,$00,$0C,12,$1F
        DB      10,$00,$0E,9,$1F
        DB      12,$00,$10,6,$1F
        DB      12,$00,$10,3,$1F
        DB      0
SFXD_KICK:                      ; bass drum for the mission music
        DB      1,$00,$07,15,$08
        DB      2,$00,$09,13,$0C
        DB      0
SFXD_WIN:
        DB      5,$A8,0,13,0
        DB      5,$8E,0,13,0
        DB      5,$70,0,13,0
        DB      5,$54,0,14,0
        DB      14,$47,0,15,0
        DB      0
SFXD_LOSE:
        DB      8,$54,0,13,0
        DB      8,$70,0,13,0
        DB      8,$8E,0,13,0
        DB      20,$B0,0,13,0
        DB      0
SFXD_TICK:
        DB      2,$30,0,10,0
        DB      0
SFXD_BIP:                       ; one short beep per second of the time bonus
        DB      2,$28,0,13,0
        DB      0
SFXD_LONG:                      ; extra life: one long beep
        DB      45,$20,0,13,0
        DB      0
SFXD_OVER:
        DB      12,$80,0,14,0
        DB      12,$A0,0,14,0
        DB      12,$C0,0,14,0
        DB      40,$F0,1,14,0
        DB      0

; SFX_PLAY: A = sound id
SFX_PLAY:
        PUSH    AF
        LD      A,(ATT)
        OR      A
        JR      Z,SFP1
        POP     AF                      ; demo: no game sounds
        RET
SFP1:   POP     AF
        ADD     A,A
        LD      L,A
        LD      H,0
        LD      DE,SFX_TABLE
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        EX      DE,HL
        LD      (SFXPTR),HL
        XOR     A
        LD      (SFXT),A
        RET

; SFX_STOP: a running effect is cut off and channel A is silent (the tune, if any, is not touched)
SFX_STOP:
        LD      HL,(SFXPTR)
        LD      A,H
        OR      L
        RET     Z
        LD      HL,0
        LD      (SFXPTR),HL
        LD      E,0
        LD      A,8
        JP      PSGW

SOUND_UPDATE:
        LD      HL,(SFXPTR)
        LD      A,H
        OR      L
        RET     Z
        LD      A,(SFXT)
        OR      A
        JR      Z,SU_NEXT
        DEC     A
        LD      (SFXT),A
        RET     NZ
SU_NEXT:
        LD      A,(HL)
        OR      A
        JR      Z,SU_END
        LD      B,A
        LD      A,(HZLIM)
        CP      60
        LD      A,B
        CALL    NZ,SFX_DUR50            ; durations are in 60 Hz frames: x5/6 at 50 Hz
        LD      (SFXT),A
        INC     HL
        LD      E,(HL)
        XOR     A
        CALL    PSGW
        INC     HL
        LD      E,(HL)
        LD      A,1
        CALL    PSGW
        INC     HL
        LD      E,(HL)
        LD      A,8
        CALL    PSGW
        INC     HL
        LD      A,(HL)
        INC     HL
        LD      (SFXPTR),HL
        OR      A
        JR      Z,SU_TONE
        LD      E,A
        LD      A,6
        CALL    PSGW
        LD      E,$B0           ; tone + noise on channel A (B and C tone stay on)
        JR      SU_MIX
SU_TONE:
        LD      E,$B8           ; tone only on channel A
SU_MIX: LD      A,7
        JP      PSGW
SU_END:
        LD      HL,0
        LD      (SFXPTR),HL
        LD      E,0
        LD      A,8
        JP      PSGW

; ---- init / silence ----
SOUND_INIT:
        LD      E,$B8                   ; tone on A, B, C; noise off
        LD      A,7
        CALL    PSGW
SND_QUIET:
        LD      A,(ATT)
        OR      A
        RET     NZ                      ; demo: leave the title tune alone
        LD      E,0
        LD      A,8
        CALL    PSGW
        LD      A,9
        CALL    PSGW
        LD      A,10
        JP      PSGW

; ---- falling-star whistles: pitch drops while the object falls ----
; the first two active objects get channel B and C (two stars = two whistles)
FALL_SOUND:
        LD      IX,OBJ
        LD      B,4
        LD      C,0                     ; channels used so far
FS1:    LD      A,C
        CP      2
        JR      NC,FS_NEXT
        LD      A,(IX+0)
        OR      A
        JR      Z,FS_NEXT
        LD      L,(IX+3)
        LD      H,0
        ADD     HL,HL
        LD      DE,40
        ADD     HL,DE                   ; period = 40 + 2*y
        LD      A,(IX+7)
        OR      A
        JR      Z,FS_P
        LD      DE,90                   ; bombs whistle lower
        ADD     HL,DE
FS_P:   LD      A,C
        ADD     A,A
        ADD     A,2                     ; tone register 2 (B) or 4 (C)
        LD      D,A
        LD      E,L
        CALL    PSGW
        LD      A,D
        INC     A
        LD      E,H
        CALL    PSGW
        LD      A,C
        ADD     A,9                     ; volume register 9 (B) or 10 (C)
        LD      E,7
        CALL    PSGW
        INC     C
FS_NEXT:
        LD      DE,16
        ADD     IX,DE
        DJNZ    FS1
FS_SIL: LD      A,C
        CP      2
        RET     NC
        ADD     A,9
        LD      E,0
        CALL    PSGW
        INC     C
        JR      FS_SIL

; ---- mission screen music: pumping arpeggio bass (channel B) + kick (channel A) ----
MUSIC_START:
        LD      A,(HZLIM)
        CP      60
        LD      A,4
        JR      NZ,MS1
        INC     A
MS1:    LD      (MUSSTEPFR),A
        LD      A,1
        LD      (MUSFR),A
        XOR     A
        LD      (MUSSTEP),A
        INC     A
        LD      (MUSON),A
        RET
MUSIC_STOP:
        XOR     A
        LD      (MUSON),A
        LD      E,0
        LD      A,9
        JP      PSGW
MUSIC_UPDATE:
        LD      A,(MUSON)
        OR      A
        RET     Z
        LD      A,(MUSFR)
        DEC     A
        LD      (MUSFR),A
        RET     NZ
        LD      A,(MUSSTEPFR)
        LD      (MUSFR),A
        LD      A,(MUSSTEP)
        ADD     A,A
        LD      E,A
        LD      D,0
        LD      HL,MUS_NOTES
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        LD      A,2
        CALL    PSGW
        LD      E,D
        LD      A,3
        CALL    PSGW
        LD      A,(MUSSTEP)
        AND     3
        LD      E,A
        LD      D,0
        LD      HL,MUS_VOL
        ADD     HL,DE
        LD      E,(HL)
        LD      A,9
        CALL    PSGW
        LD      A,(MUSSTEP)
        AND     7
        JR      NZ,MU_NK
        LD      A,SFX_KICK
        CALL    SFX_PLAY
MU_NK:  LD      A,(MUSSTEP)
        INC     A
        AND     15
        LD      (MUSSTEP),A
        RET
MUS_VOL: DB     15,9,12,8
        INCLUDE "mus.inc"

; SFX_DUR50: A = frames at 60 Hz -> A = frames at 50 Hz (x5/6, rounded, at least 1)
SFX_DUR50:
        PUSH    BC
        LD      B,A
        ADD     A,A
        ADD     A,A
        ADD     A,B                     ; 5 * duration
        LD      B,0
SD1:    SUB     6
        JR      C,SD2
        INC     B
        JR      SD1
SD2:    ADD     A,6                     ; remainder
        CP      3
        JR      C,SD3
        INC     B
SD3:    LD      A,B
        OR      A
        JR      NZ,SD4
        INC     A
SD4:    POP     BC
        RET
