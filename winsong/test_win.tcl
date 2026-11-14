set ss_d "F:/MSX Projects/Shooting Stars 2026/winsong"
set cur ""; set f ""
proc psg {r} { return [debug read "PSG regs" $r] }
proc key {bit} { keymatrixdown 0 $bit; after time 0.2 "keymatrixup 0 $bit" }
proc samp {} {
  global f n
  if {$f != ""} { puts $f [format "%.2f %02X%02X %02X%02X %02X%02X %02X %d %d %d" [expr {$n*0.01}] [psg 1] [psg 0] [psg 3] [psg 2] [psg 5] [psg 4] [psg 7] [psg 8] [psg 9] [psg 10]]; incr n }
  after time 0.01 samp
}
proc start {i bit} { global f n ss_d; if {$f != ""} { close $f }; set f [open "$ss_d/psg$i.log" w]; set n 0; key $bit }
set n 0
after time 0.5 samp
after time 6 { screenshot "F:/MSX Projects/Shooting Stars 2026/winsong/ui_ready.png" }
after time 7 { start 1 0x02 }
after time 8 { screenshot "F:/MSX Projects/Shooting Stars 2026/winsong/ui_playing.png" }
after time 27 { start 2 0x04 }
after time 46 { start 3 0x08 }
after time 62 { start 4 0x10 }
after time 84 { close $f; exit }
set speed 300
