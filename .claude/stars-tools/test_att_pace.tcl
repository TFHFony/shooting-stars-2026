set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set t0 -1
proc rd {} { global ss_d
  if {[peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} {
    set f [open "$ss_d/attpace.log" a]; puts $f "[expr {[machine_info time]}] tl [peek 0xC399] att [peek 0xC3E5]"; close $f }
  after time 1 rd }
after time 5 rd
after time 150 exit
set speed 300
