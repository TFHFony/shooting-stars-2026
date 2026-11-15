set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set cnt 0; set n 0
proc tap {} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
proc tick {} {
  global last cnt n ss_d
  set st [peek 0xC3B5]
  if {$st != $last} { set last $st; set cnt 0 } else { incr cnt }
  if {$st == 0 && $cnt == 14} tap
  if {$st == 1 && $cnt == 4} tap
  if {$st == 2 && $cnt >= 6 && $cnt % 3 == 0 && $n < 6} { screenshot "$ss_d/shots/lv12_$n.png"; incr n }
  after time 0.5 tick
}
after time 12 { poke 0xC3BA 11 }
after time 10 tick
after time 80 exit
set speed 300
