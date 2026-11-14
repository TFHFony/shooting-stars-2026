set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set f [open "$ss_d/song_title1.log" w]
proc psg {r} { return [debug read "PSG regs" $r] }
proc samp {} {
  global f
  puts $f [format "%02X%02X %02X%02X %02X%02X %02X %02X %d %d %d" [psg 1] [psg 0] [psg 3] [psg 2] [psg 5] [psg 4] [psg 6] [psg 7] [psg 8] [psg 9] [psg 10]]
  after time 0.01 samp
}
set speed 300
after time 6 samp
after time 70 { close $f; exit }
after time 60 { keymatrixdown 8 0x01 }
after time 60.4 { keymatrixup 8 0x01 }
