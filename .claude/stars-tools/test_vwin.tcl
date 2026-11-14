set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set n 0; set vn 0; set sent 0; set f ""
proc psg {r} { return [debug read "PSG regs" $r] }
proc tick {} {
  global n vn sent f ss_d
  incr n
  set st [peek 0xC3B5]
  if {$n == 700} { poke 0xC3BA 11 }
  if {$n >= 900 && $n % 60 == 0 && ($st == 0 || $st == 1)} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
  if {$st == 2 && !$sent && [peek 0xC399] < 59} { poke 0xC398 99; set sent 1 }
  if {$st == 4} {
    if {$f == ""} { set f [open "$ss_d/vwin.log" w] }
    puts $f [format "%.2f %02X%02X %02X%02X %02X%02X %02X %d %d %d" [expr {$vn*0.01}] [psg 1] [psg 0] [psg 3] [psg 2] [psg 5] [psg 4] [psg 7] [psg 8] [psg 9] [psg 10]]
    incr vn
    if {$vn > 2100} { close $f; exit }
  }
  after time 0.01 tick
}
set speed 300
after time 0.5 tick
after time 120 { exit }
