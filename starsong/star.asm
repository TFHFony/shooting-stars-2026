; STAR.ASM - "Star Run": 3-channel PSG tune player, 8 KB ROM (4000h). Song from song.inc.
FRM     EQU 0C000H      ; frame in row 0-4
DT      EQU 0C001H      ; drum type 0 none, 1 kick, 2 snare, 3 hat
DC      EQU 0C002H      ; drum step
SPTR    EQU 0C003H      ; song pointer
CV      EQU 0C010H      ; 3 volumes
STA     EQU 0C008H      ; frames since note start, A B C
STB     EQU 0C009H
STC     EQU 0C00AH
PER     EQU 0C020H      ; 3 periods
RB      EQU 0C030H      ; PSG register image, 11 bytes

CHN     MACRO per,vol,svol,st
        LOCAL off,done
        LD A,(HL)
        INC HL
        OR A
        JR Z,done
        INC A
        JR Z,off
        DEC A
        PUSH HL
        LD L,A
        LD H,0
        ADD HL,HL
        LD DE,NOTES-2
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        LD (per),DE
        LD A,svol
        LD (vol),A
        XOR A
        LD (st),A
        POP HL
        JR done
off:    XOR A
        LD (vol),A
done:
        ENDM

ENVC    MACRO cv,floor,mask
        LOCAL no
        LD A,(FRM)
        AND mask
        JR NZ,no
        LD A,(cv)
        CP floor+1
        JR C,no
        DEC A
        LD (cv),A
no:
        ENDM

        ORG 4000H
        DB "AB"
        DW INIT,0,0,0,0,0

INIT:   DI
        LD SP,0F380H
        LD HL,0C000H
        LD DE,0C001H
        LD BC,63
        LD (HL),0
        LDIR
        LD HL,SONG
        LD (SPTR),HL
        IM 1
LOOP:   EI
        HALT
        CALL TICK
        JR LOOP

TICK:   LD A,(FRM)
        OR A
        CALL Z,ROW
        ENVC CV,7,1
        ENVC CV+1,3,0
        ENVC CV+2,9,3
        CALL BUILD
        LD HL,STA
        LD B,3
IL:     LD A,(HL)
        INC A
        JR Z,S2
        LD (HL),A
S2:     INC HL
        DJNZ IL
        LD A,(FRM)
        INC A
        CP 5
        JR C,T1
        XOR A
T1:     LD (FRM),A
        RET

ROW:    LD HL,(SPTR)
        LD A,(HL)
        CP 0FEH
        JR NZ,R1
        INC HL
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
R1:     CHN PER,CV,15,STA
        CHN PER+2,CV+1,11,STB
        CHN PER+4,CV+2,13,STC
        LD A,(HL)
        INC HL
        OR A
        JR Z,R2
        LD (DT),A
        XOR A
        LD (DC),A
R2:     LD (SPTR),HL
        RET

BUILD:  LD HL,PER
        LD DE,RB
        LD BC,6
        LDIR
        LD A,(CV)
        LD (RB+8),A
        LD A,(CV+1)
        LD (RB+9),A
        LD A,(CV+2)
        LD (RB+10),A
        XOR A
        LD (RB+6),A
        LD A,0B8H
        LD (RB+7),A
        LD A,(STA)
        CP 4
        JR NC,V1
        LD E,A
        LD D,0
        LD HL,SCP
        ADD HL,DE
        LD A,(HL)
        JR V3
V1:     CP 6
        LD A,0
        JR C,V3
        LD A,(STA)
        AND 7
        LD E,A
        LD D,0
        LD HL,VIB
        ADD HL,DE
        LD A,(HL)
V3:     LD HL,(RB)
        CALL ADJ
        LD (RB),HL
        LD A,(STB)
        CP 3
        LD A,0
        JR NC,V4
        LD A,(STB)
        LD E,A
        LD D,0
        LD HL,ZAP
        ADD HL,DE
        LD A,(HL)
V4:     LD HL,(RB+2)
        CALL ADJ
        LD (RB+2),HL
        CALL DRUM
        LD HL,RB
        LD B,11
        LD D,0
WL:     LD A,D
        OUT (0A0H),A
        LD A,(HL)
        OUT (0A1H),A
        INC HL
        INC D
        DJNZ WL
        RET

DRUM:   LD A,(DT)
        OR A
        RET Z
        LD B,A
        LD A,(DC)
        LD C,A
        INC A
        LD (DC),A
        DEC B
        JR Z,KICK
        DEC B
        JR Z,SNARE
HAT:    LD A,C
        CP 1
        JR NC,DEND
        LD A,9
        LD (RB+10),A
        LD A,2
        JR NOISE
SNARE:  LD A,C
        CP 5
        JR NC,DEND
        LD B,A
        ADD A,A
        ADD A,B
        NEG
        ADD A,15
        LD (RB+10),A
        LD A,0CH
        LD (RB+6),A
        LD A,C
        CP 2
        LD A,9CH
        JR NC,SM
        LD A,98H
        LD HL,1A0H
        LD (RB+4),HL
SM:     LD (RB+7),A
        RET
NOISE:  LD (RB+6),A
        LD A,9CH
        LD (RB+7),A
        RET
KICK:   LD A,C
        CP 5
        JR NC,DEND
        LD E,C
        LD D,0
        LD HL,KV
        ADD HL,DE
        LD A,(HL)
        LD (RB+10),A
        LD HL,KP
        ADD HL,DE
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        LD (RB+4),DE
        LD A,C
        OR A
        RET NZ
        LD A,6
        LD (RB+6),A
        LD A,98H
        LD (RB+7),A
        RET
DEND:   XOR A
        LD (DT),A
        RET

ADJ:    OR A
        RET Z
        LD C,A
        LD A,L
        RLCA
        RLCA
        AND 3
        LD B,A
        LD A,H
        ADD A,A
        ADD A,A
        OR B
        LD E,A
        LD D,0
        LD A,C
        OR A
        JP M,SUBL
        LD B,A
AL:     ADD HL,DE
        DJNZ AL
        RET
SUBL:   NEG
        LD B,A
SL:     OR A
        SBC HL,DE
        DJNZ SL
        RET
SCP:    DB 4,2,1,0
VIB:    DB 0,1,1,0,0,-1,-1,0
ZAP:    DB -2,-1,0

KP:     DW 170H,240H,380H,520H,740H
KV:     DB 15,15,15,13,10

        INCLUDE "song.inc"

        DS 8000H-$,0FFH
