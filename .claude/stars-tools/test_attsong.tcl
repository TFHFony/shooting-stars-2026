set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
proc rd {} { global ss_d
  set st [peek 0xC3B5]; set a [peek 0xC3E5]
  set f [open "$ss_d/attsong.log" a]
  puts $f "[format %.2f [machine_info time]] state $st att $a lv [expr {[peek 0xC396]+1}] sptr [expr {[peek 0xC403]+256*[peek 0xC404]}]"
  close $f
  after time 0.05 rd }
after time 5 rd
after time 160 exit
set speed 300
