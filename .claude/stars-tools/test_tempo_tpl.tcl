set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set f [open "$ss_d/@LOG@" w]
set n 0
proc psg {r} { return [debug read "PSG regs" $r] }
proc samp {} {
  global f n
  puts $f [format "%.2f %02X%02X %d %d %d" [expr {$n*0.01}] [psg 5] [psg 4] [psg 8] [psg 9] [psg 10]]
  incr n
  after time 0.01 samp
}
set speed 300
after time @START@ samp
after time @END@ { close $f; exit }
