# Measures the gaps between calls of the tune player (SG.TICK) while the title / attract mode / story / level screens run
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set cnt 0; set big 0
set f [open "$ss_d/tickgap.log" w]
proc hit {} { global last cnt big f
  set t [machine_info time]
  if {$last >= 0} { set g [expr {$t-$last}]
    if {$g > 0.0215} { incr big; puts $f [format "%.3f gap %.1f ms state %d att %d" $t [expr {$g*1000}] [peek 0xC3B5] [peek 0xC3E5]] } }
  set last $t; incr cnt }
debug set_bp @SG.TICK@ {} { hit }
proc fin {} { global f cnt big; puts $f "ticks $cnt late-gaps $big"; close $f; exit }
proc tap {} { keymatrixdown 8 0x01; after time 0.3 "keymatrixup 8 0x01" }
foreach t {112 118 124 130 136 142} { after time $t tap }
set speed 300
after time 160 fin
