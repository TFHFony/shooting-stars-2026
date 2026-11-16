set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots"
set lv $env(LV); set tag $env(TAG); set n 0
debug set_bp @AT_GO+5@ {} { reg A [expr {$::lv-1}] }
proc chk {} { global n d lv tag
  if {[peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} { incr n
    if {$n == 16 || $n == 18 || $n == 20 || $n == 22} { screenshot "$d/q_${tag}_lv${lv}_$n.png" }
     }
  after time 0.5 chk }
after time 1 chk
after time 120 exit
set speed 300
