; logo palette (raw MSX2 palette bytes)
PAL_LOGO:
        DB 0,0,1,0,17,0,17,1,33,1,18,2,19,2,34,2,66,2,35,3,83,3,99,4,53,5,70,6,116,6,118,7
; victory screen palette
PAL_VICTORY:
        DB 1,0
        DB 3,0
        DB 36,0
        DB 69,0
        DB 101,1
        DB 114,7
        DB 112,4
        DB 114,1
        DB 18,0
        DB 114,3
        DB 84,0
        DB 54,7
        DB 87,7
        DB 6,4
        DB 103,6
        DB 119,7
PAL_FONY:
        DB 0,0
        DB 17,1
        DB 50,0
        DB 66,1
        DB 51,3
        DB 84,3
        DB 85,5
        DB 119,7
        DB 0,0
        DB 0,0
        DB 0,0
        DB 0,0
        DB 0,0
        DB 0,0
        DB 0,0
        DB 0,0
PRES_FADE:
        DB 0,0,0,0,0,0
        DB 0,0,17,0,17,1
        DB 17,0,17,1,34,2
        DB 17,0,34,1,51,3
        DB 33,0,50,2,68,4
        DB 33,0,67,2,85,5
        DB 50,0,67,3,102,6
        DB 50,0,84,3,119,7
PAL_VICTORY_LOW:
        DB 1,0
        DB 112,6
        DB 115,7
        DB 112,4
        DB 71,4
        DB 0,0
        DB 37,2
        DB 7,6
        DB 18,0
        DB 7,6
        DB 87,2
        DB 117,2
        DB 39,3
        DB 117,1
        DB 103,6
        DB 119,7
VIC_SPLIT EQU 133
VIC_SH:
        DB 7,6,87,2,117,2,39,3,7,6,87,2,117,2
; fixed game colours 0..8 (RB,G)
PAL_FIXED:
        DB 0,0
        DB 119,7
        DB 112,6
        DB 113,1
        DB 2,6
        DB 7,6
        DB 68,4
        DB 39,3
        DB 18,1
; background gradient colours 9..15 per hue
PAL_HUES:
        DB 16,1,65,1,97,2,113,3,114,4,100,6,115,6
        DB 16,1,66,1,97,1,113,2,114,3,100,6,115,5
        DB 1,1,17,4,19,6,20,7,37,7,70,6,55,7
        DB 17,0,20,2,22,2,23,1,39,2,86,4,71,3
        DB 16,0,52,1,102,1,119,1,118,2,100,4,117,3
        DB 0,1,65,3,97,6,97,7,98,7,68,6,83,7
        DB 1,0,19,4,22,6,23,6,39,6,70,4,55,5
        DB 17,0,36,1,54,1,87,1,87,2,101,4,119,3
NUM_HUES EQU 8
