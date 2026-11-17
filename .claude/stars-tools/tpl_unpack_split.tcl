# LOADIMG of every image; splits the time into UNPACK (decoder) and the rest (VWR + OTIR), and counts the tokens (ZX_L1 passes)
set ::res {}; set ::i 0; set ::t0 0; set ::tu 0; set ::tu0 0; set ::tok 0
proc call {i} { set ::t0 [machine_info time]; set ::tu 0; set ::tok 0
  poke 0xC700 0x18; poke 0xC701 0xFE
  poke 0xF2FE 0x00; poke 0xF2FF 0xC7
  reg SP 0xF2FE; reg A $i; reg PC @LOADIMG@; reg IY 0 }
debug set_bp @UNPACK@ {} { set ::tu0 [machine_info time] }
debug set_bp 0x4DBC {} { set ::tu [expr {$::tu + [machine_info time] - $::tu0}] }
debug set_bp @ZX_L1@ {} { incr ::tok }
debug set_bp 0xC700 {} { set dt [expr {([machine_info time]-$::t0)*1000}]
  lappend ::res [format "image %d  total %.1f ms  unpack %.1f ms  tokens %d" $::i $dt [expr {$::tu*1000}] $::tok]
  incr ::i
  if {$::i < 8} { call $::i } else { set f [open $::env(OUT) w]; foreach l $::res { puts $f $l }; close $f; exit } }
after time 30 { call 0 }
set speed 300
