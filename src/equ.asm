; ============================================================
; SHOOTING STARS 2026 -- equ.asm
; BIOS entries, VDP, RAM layout
; ============================================================
RSLREG  EQU $0138
ENASLT  EQU $0024
CHGMOD  EQU $005F
RDSLT   EQU $000C
WRTVDP  EQU $0047
CHSNS   EQU $009C
CHGET   EQU $009F
KILBUF  EQU $0156
GTSTCK  EQU $00D5
GTTRIG  EQU $00D8
SNSMAT  EQU $0141
GICINI  EQU $0090
EXPTBL  EQU $FCC1
RG1SAV  EQU $F3E0
RG8SAV  EQU $FFE7
RG9SAV  EQU $FFE8
CGPNT   EQU $F91F
CLIKSW  EQU $F3DB
JIFFY   EQU $FC9E

H_KEYI  EQU $FD9A       ; BIOS interrupt hooks (5 bytes each, RAM)
H_TIMI  EQU $FD9F
R15SH   EQU $C450       ; 2 while the VDP status register select (R#15) is 2 in WAIT_CE, else 0
OLDK    EQU $C451       ; 6: copy of the old H.KEYI hook + RET
OLDT    EQU $C457       ; 6: copy of the old H.TIMI hook + RET
QSPR    EQU $C45F       ; signed vertical scroll of the current quake step (lines): the sprites move along
; high-score table: 5 x (3 name letters, score low, score high), best first (screens: hsmod.asm, hsbonus.asm).
HSTAB   EQU $C500       ; 25 bytes
SCORE   EQU $C519       ; 2: score of the game in progress
HSPOS   EQU $C51B       ; row of the new entry ($FF none)
BSEC    EQU $C51D       ; time bonus screen: seconds still to count
BPTS    EQU $C51E       ; points per second (= level number)
KIBUF   EQU $C520       ; 2: text entry (KEYIN): buffer
KIDRAW  EQU $C522       ; 2: routine that redraws the field
KIMAX   EQU $C524       ; maximum characters
KIMIN   EQU $C525       ; minimum characters for ENTER
KIDIG   EQU $C526       ; 1: digits are allowed too
STON    EQU $C527       ; 1: the stars and bombs of the story / high-score screens are moving
STFR    EQU $C528       ; frame counter of that movement
STBASE  EQU $C529       ; 2: the 8 base positions (y, x)
SPKT    EQU $C52C       ; glitter: age in frames (0 = none)
SPKP    EQU $C52D       ; glitter: sprite pattern of this frame
UP_MIR  EQU $C52E       ; 1: LOADIMG mirrors every chunk left/right
SPKD    EQU $C530       ; 6 sparks x 8 bytes: x, y, vx, vy (8.8 fixed point)
BANK1   EQU $6000       ; ASCII16 bank register for $4000-$7FFF
BANK2   EQU $7000       ; ASCII16 bank register for $8000-$BFFF

; sprite tables: the top of VRAM page 1 ($EC00..$F7FF, above the 212 rows of the upside-down copy) so that the rows
; 212..255 of page 0 are free (HUD staging, the black rows the quake scroll shows). R#5 = $DF, R#11 = 1, R#6 = 30.
SPR_COL EQU $EC00       ; sprite colour table (SCREEN 5)
SPR_ATT EQU $EE00
SPR_PAT EQU $F000

CARTY   EQU 184         ; sprite top of the cart
HIDEY   EQU 224         ; Y for a hidden sprite (216 would end the list!)
HUDH    EQU 12

DECBUF  EQU $C800       ; unpack buffer (6784 bytes, up to $E27F)

; ---- RAM ($C000+) ----
BUF     EQU $C000       ; 128 bytes: unpacker copy buffer, colour table build
FONT    EQU $C080       ; 512 bytes: chars 32..95 (8x8) copied from the BIOS font
SPRSH   EQU $C280       ; 64 bytes: sprite attribute shadow (16 sprites)
ROWBUF  EQU $C2C0       ; 16 bytes
OBJ     EQU $C300       ; 4 objects x 16 bytes
LV      EQU $C340       ; level data copy (28 bytes)
VAR     EQU $C380

V_RND   EQU VAR+0       ; 2
UP_SRC  EQU VAR+2       ; 2
UP_LEN  EQU VAR+4       ; 2
UP_OFF  EQU VAR+6       ; 2: the last ZX0 offset, negative (unpacker)
UP_A    EQU VAR+8
UP_N    EQU VAR+9
TX      EQU VAR+10
TY      EQU VAR+11
TFGH    EQU VAR+12
TFGL    EQU VAR+13
TFGB    EQU VAR+14
TSC     EQU VAR+15
FX      EQU VAR+16
FY      EQU VAR+17
FW      EQU VAR+18
FH      EQU VAR+19
FC      EQU VAR+20
GLYPH   EQU VAR+21
LEVEL   EQU VAR+22
LIVES   EQU VAR+23
GOT     EQU VAR+24
TIMELEFT EQU VAR+25
FRAMECNT EQU VAR+26
HZLIM   EQU VAR+27
CXL     EQU VAR+28      ; cart X 8.8 (low=fraction, high=pixel)
CXH     EQU VAR+29
CVXL    EQU VAR+30      ; cart velocity 8.8 signed
CVXH    EQU VAR+31
DIRV    EQU VAR+32      ; 0 none, 1 left, 2 right
SPAWNT  EQU VAR+33
FLASHT  EQU VAR+34
HUDDIRTY EQU VAR+35
NUMBUF  EQU VAR+36      ; 4
SFXPTR  EQU VAR+40      ; 2
SFXT    EQU VAR+42
TMPK    EQU VAR+43
RESULT  EQU VAR+44
WAITC   EQU VAR+45      ; 2
TSTR    EQU VAR+47      ; 2
TCOLV   EQU VAR+49
TXS     EQU VAR+50
R1VAL   EQU VAR+52
STATE   EQU VAR+53      ; debug: 0 title,1 mission,2 play,3 panel
MSUF    EQU VAR+54      ; 2
MNUM    EQU VAR+56
STARTLV EQU VAR+58
TFG2H   EQU VAR+59
TFG2L   EQU VAR+60
TFG2B   EQU VAR+61
CURH    EQU VAR+62
CURL    EQU VAR+63
CURB    EQU VAR+64
MUSON   EQU VAR+65
MUSSTEP EQU VAR+66
MUSFR   EQU VAR+67
MUSSTEPFR EQU VAR+68
VICPH   EQU VAR+69
VICFR   EQU VAR+70
IMG_N   EQU VAR+71
IMG_LEN EQU VAR+72      ; 2
BL_SX   EQU VAR+74
BL_SY   EQU VAR+75
BL_DX   EQU VAR+76
BL_DY   EQU VAR+77
BL_NX   EQU VAR+78
BL_NY   EQU VAR+79
INTY    EQU VAR+80
FADELV  EQU VAR+81
IFRM    EQU VAR+82      ; 2
IPHASE  EQU VAR+84
SONGDIV EQU VAR+86
V_CS    EQU VAR+87      ; cart speed (8.8), scaled at 50 Hz so the game plays at the 60 Hz pace
V_NCS   EQU VAR+89
V_ACC   EQU VAR+91      ; ice: acceleration, friction, max speed
V_FR    EQU VAR+93
V_MAX   EQU VAR+95
V_NMAX  EQU VAR+97
V_SPR   EQU VAR+99      ; random spread of the spawn delay (16 at 60 Hz, 19 at 50 Hz)
ATT     EQU VAR+101     ; 1 = attract mode (demo play: no game sounds, computer-steered cart)
ATIDLE  EQU VAR+102     ; title idle timer: frames, seconds
ATSEC   EQU VAR+103
ATWT    EQU VAR+104     ; wander timer / direction of the demo cart
ATWD    EQU VAR+105
ADJ0    EQU VAR+106     ; display adjust register R#18 as found at start-up
QKT     EQU VAR+107     ; quake timer
QKV     EQU VAR+108
UP_IYV  EQU VAR+109     ; 2: where the unpacker jumps after every match (ZX_L1 or ZX_POLL)
HUDXG   EQU VAR+111     ; x of the star counter in the HUD
SEL     EQU VAR+112     ; title menu: 0 START, 1 PASSWORD
MNUP    EQU VAR+113
PWCNT   EQU VAR+114
PWLV    EQU VAR+115
STG     EQU 232         ; hidden lines below the picture where HUD fields are drawn before they are copied up
UDON    EQU VAR+116     ; 1 while an upside-down level is on (flipped sprite patterns / colour tables)
REVF    EQU VAR+117     ; 1 = left/right reversed right now
INTFR   EQU VAR+100     ; intro scroll fraction (50 Hz)
SONGON  EQU VAR+85      ; title-screen song playing (player RAM is at $C400..$C43F)      ; first level of a new game (0; only changed by test scripts)

; ---- level data layout (copied from LEVELS) ----
LV_BG    EQU LV+0
LV_HUE   EQU LV+1
LV_N     EQU LV+2
LV_TIME  EQU LV+3
LV_SPD   EQU LV+4       ; word 8.8
LV_PATH  EQU LV+6
LV_SH    EQU LV+7
LV_RATE  EQU LV+8       ; word
LV_MAXOBJ EQU LV+10
LV_SINT  EQU LV+11
LV_RULE  EQU LV+12
LV_BOMBP EQU LV+13
LV_MORPHP EQU LV+14
LV_MMODE EQU LV+15
LV_ICE   EQU LV+16
LV_GOOD  EQU LV+17
LV_REACH EQU LV+18
LV_MARGIN EQU LV+19
LV_BADSH EQU LV+20
LV_BADCOL EQU LV+21
LV_QUAKE EQU LV+22       ; spacequake strength (0 = none)
LV_FLAGS EQU LV+23       ; bit 0: left/right reversed, bit 1: upside down, bit 2: controls flip after every star
LV_T1    EQU LV+24
LV_T2    EQU LV+26
LV_SIZE  EQU 28

SFX_CATCH EQU 0
SFX_BAD   EQU 1
SFX_KICK  EQU 2
SFX_WIN   EQU 3
SFX_LOSE  EQU 4
SFX_TICK  EQU 5
SFX_OVER  EQU 6
SFX_BOMB  EQU 7
SFX_BIP   EQU 8
SFX_LONG  EQU 9
