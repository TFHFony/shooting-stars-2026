set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set k 0
proc rd {} { global ss_d k
  set f [open "$ss_d/attract.log" a]
  puts $f "[format %3d $k] state [peek 0xC3B5] att [peek 0xC3E5] lv [peek 0xC396] got [peek 0xC398] cx [peek 0xC39D] time [peek 0xC39A] songon [peek 0xC3D5] hz [peek 0xC393] regs [debug read "PSG regs" 8] [debug read "PSG regs" 9] [debug read "PSG regs" 10]"
  close $f
  incr k
  if {[peek 0xC3B5] == 2 && $k % 3 == 0} { screenshot "$ss_d/shots/att$k.png" }
  after time 2 rd }
after time 5 rd
after time 250 { keymatrixdown 8 0x01 }
after time 252 { keymatrixup 8 0x01 }
after time 262 { rd; exit }
set speed 300
