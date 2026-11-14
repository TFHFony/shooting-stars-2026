set frameskip 0
set n 0
proc tick {} {
  global n
  incr n
  set st [peek 0xC3B5]
  if {$n == 700} { poke 0xC3BA 5 }
  if {$n >= 900 && $n % 60 == 0 && $st == 0} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
  if {$st == 1 && !$::shot1} { set ::shot1 1; after time 1.5 { screenshot "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots/l6_mission.png" } }
  after time 0.01 tick
}
set shot1 0
after time 0.5 tick
after time 60 { exit }
