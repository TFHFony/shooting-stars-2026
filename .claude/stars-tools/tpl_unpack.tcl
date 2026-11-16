# calls LOADIMG for every image (A = 0..7) from the title screen, logs a checksum of the VRAM it produced and the time it took.
set ::res {}; set ::i 0; set ::t0 0
proc sumvram {addr n} { set b [debug read_block "VRAM" $addr $n]; binary scan $b c* l; set s 0; set k 0; foreach v $l { incr k; set s [expr {($s + ($v & 255) * (($k % 251) + 1)) % 1000000007}] }; return $s }
proc clearvram {} { set z [string repeat "\x00" 27136]; debug write_block "VRAM" 0 $z; debug write_block "VRAM" 0x8000 $z }
proc call {i} { clearvram; set ::t0 [machine_info time]
  poke 0xC700 0x18; poke 0xC701 0xFE
  poke 0xF2FE 0x00; poke 0xF2FF 0xC7
  reg SP 0xF2FE; reg A $i; reg PC @LOADIMG@; reg IY 0 }
debug set_bp 0xC700 {} { set dt [expr {([machine_info time]-$::t0)*1000}]
  lappend ::res [format "image %d  vram0 %d  vram1 %d  time %.1f ms" $::i [sumvram 0 27136] [sumvram 0x8000 27136] $dt]
  incr ::i
  if {$::i < 8} { call $::i } else { set f [open $::env(OUT) w]; foreach l $::res { puts $f $l }; close $f; exit } }
after time 30 { poke 0xC3F0 0; poke 0xC3F4 0; call 0 }
set speed 300
