set lv 16
debug set_bp @AT_GO+5@ {} { reg A [expr {$::lv-1}] }
set n 0
proc chk {} { global n
  if {[peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} { incr n
    if {$n == 20} { screenshot "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots/dbg_shot.png" }
    if {$n > 19 && $n < 22} {
      set s ""; for {set i 0} {$i < 40} {incr i} { append s [format "%d " [peek [expr {0xC280+$i}]]] }
      set f [open "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/dbg.log" a]
      puts $f "qspr [peek 0xC45F] diag [peek 0xC45D] cxh [peek 0xC39D] sh: $s"; close $f } }
  after time 0.5 chk }
after time 1 chk
after time 100 exit
set speed 300
