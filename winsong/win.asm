; ============================================================
; WINSONGS -- test ROM with 4 versions of the "WIN" tune for Shooting Stars 2026
; Press 1..4 to play a version, SPACE to stop.
; ============================================================
INITXT  EQU 006CH
SETWRT  EQU 0053H
GICINI  EQU 0090H
LINL40  EQU 0F3AEH
NEWKEY  EQU 0FBE5H
PREV0   EQU 0C450H              ; variables live in RAM
PREV8   EQU 0C451H
SHOWN   EQU 0C452H
DIV6    EQU 0C453H

        ORG 4000H
        DB "AB"
        DW INIT,0,0,0,0,0

INIT:   DI
        LD SP,0F380H
        LD A,40
        LD (LINL40),A
        CALL INITXT
        CALL GICINI
        LD HL,T_TITLE
        LD DE,2*40+3
        CALL PUTS
        LD HL,T_HELP
        LD DE,5*40+3
        CALL PUTS
        LD HL,T_V1
        LD DE,8*40+3
        CALL PUTS
        LD HL,T_V2
        LD DE,10*40+3
        CALL PUTS
        LD HL,T_V3
        LD DE,12*40+3
        CALL PUTS
        LD HL,T_V4
        LD DE,14*40+3
        CALL PUTS
        LD HL,T_STATUS
        LD DE,18*40+3
        CALL PUTS
        LD A,0FFH
        LD (PREV0),A
        LD (PREV8),A
        XOR A
        LD (SG.PLAYING),A
        LD (SHOWN),A
        LD (DIV6),A
        EI
LOOP:   HALT
        CALL KEYS
        LD A,(SG.PLAYING)
        OR A
        JR Z,LP2
        LD A,(0FFE8H)                   ; R#9 shadow: bit 1 set = 50 Hz
        AND 2
        JR NZ,LP1
        LD A,(DIV6)                     ; 60 Hz: skip every 6th frame -> the tune runs at its 50 Hz tempo
        INC A
        CP 6
        JR C,LP0
        XOR A
        LD (DIV6),A
        JR LP2
LP0:    LD (DIV6),A
LP1:    CALL SG.TICK
LP2:
        LD A,(SHOWN)
        LD B,A
        LD A,(SG.PLAYING)
        CP B
        JR Z,LOOP
        LD (SHOWN),A                    ; the tune has ended by itself: update the status line
        OR A
        JR NZ,LOOP
        LD HL,T_DONE
        LD DE,18*40+3
        CALL PUTS
        JR LOOP

; ---- keys: 1..4 start a version, space stops (NEWKEY is kept up to date by the BIOS interrupt)
KEYS:   LD A,(NEWKEY)
        LD B,A
        LD A,(PREV0)
        LD C,A
        LD A,B
        LD (PREV0),A
        CPL
        AND C                           ; bit set = key pressed since the last frame
        LD D,A
        LD E,0
        BIT 1,D
        JR Z,K2
        LD E,1
K2:     BIT 2,D
        JR Z,K3
        LD E,2
K3:     BIT 3,D
        JR Z,K4
        LD E,3
K4:     BIT 4,D
        JR Z,K5
        LD E,4
K5:     LD A,(NEWKEY+8)
        LD B,A
        LD A,(PREV8)
        LD C,A
        LD A,B
        LD (PREV8),A
        CPL
        AND C
        BIT 0,A
        JR Z,K6
        CALL SG.STOP
        LD A,0
        LD (SHOWN),A
        LD HL,T_STOPPED
        LD DE,18*40+3
        CALL PUTS
        RET
K6:     LD A,E
        OR A
        RET Z
        PUSH AF
        DEC A
        ADD A,A
        LD L,A
        LD H,0
        LD DE,SONGTAB
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        CALL SG.START
        LD A,1
        LD (SHOWN),A
        LD HL,T_PLAYING
        LD DE,18*40+3
        CALL PUTS
        POP AF
        ADD A,'0'
        LD B,A
        LD HL,18*40+3+13
        CALL SETWRT
        LD A,B
        OUT (98H),A
        RET

; PUTS: HL = text (0 terminated), DE = VRAM address
PUTS:   PUSH HL
        EX DE,HL
        CALL SETWRT
        POP HL
PU1:    LD A,(HL)
        OR A
        RET Z
        OUT (98H),A
        INC HL
        JR PU1

T_TITLE:   DB "SHOOTING STARS - WIN TUNE TEST",0
T_HELP:    DB "PRESS 1 2 3 OR 4  (SPACE = STOP)",0
T_V1:      DB "1  FANFARE - A MAJOR, FAST ARPEGGIO",0
T_V2:      DB "2  INTRO STYLE - HOOK, MINOR>MAJOR",0
T_V3:      DB "3  SPARKLY - FASTER, RUNNING SCALES",0
T_V4:      DB "4  EPIC - SLOW, BIG DRUM ROLL END",0
T_STATUS:  DB "READY                           ",0
T_PLAYING: DB "NOW PLAYING: ",0
T_STOPPED: DB "STOPPED                         ",0
T_DONE:    DB "FINISHED                        ",0

        INCLUDE "player.inc"
        INCLUDE "songs.inc"

        DS 8000H-$,0FFH
