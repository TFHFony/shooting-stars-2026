# debug: LOADIMG of image 7 (PRESENTS), after 2 s of emulated time dump the CPU state and DECBUF
proc call {i} {
  poke 0xC700 0x18; poke 0xC701 0xFE
  poke 0xF2FE 0x00; poke 0xF2FF 0xC7
  reg SP 0xF2FE; reg A $i; reg PC @LOADIMG@; reg IY 0 }
set f [open $::env(OUT) w]
after time 30 { call 7 }
after time 32 {
  puts $::f [format "PC %04X SP %04X HL %04X DE %04X BC %04X A %02X IY %04X" [reg PC] [reg SP] [reg HL] [reg DE] [reg BC] [reg A] [reg IY]]
  set b [debug read_block "memory" 0xC800 4864]
  binary scan $b H* hx
  puts $::f $hx
  close $::f; exit }
set speed 300
