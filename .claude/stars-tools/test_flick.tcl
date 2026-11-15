set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set tag $::env(FLICK_TAG)
file mkdir "$ss_d/shots/flick_$tag"
set last -1; set cnt 0; set n 0; set capturing 0
proc key {row bit} { keymatrixdown $row $bit; after time 0.15 "keymatrixup $row $bit" }
proc grab {} {
  global ss_d tag n
  if {$n < 130} { screenshot "$ss_d/shots/flick_$tag/f[format %03d $n].png"; incr n; after frame grab }
}
proc tick {} {
  global last cnt capturing
  set st [peek 0xC3B5]
  if {$st != $last} { set last $st; set cnt 0 } else { incr cnt }
  if {$st == 0 && $cnt == 12} { key 8 0x01 }
  if {$st == 1 && $cnt == 4} { key 8 0x01 }
  if {$st == 2 && $cnt == 8 && !$capturing} { set capturing 1; poke 0xC399 30; grab }
  after time 0.5 tick
}
after time 12 tick
after time 100 exit
