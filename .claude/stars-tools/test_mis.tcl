set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set lvl 0
proc tap {} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
proc shot {l} { global ss_d; screenshot "$ss_d/shots/mis$l.png" }
# for each wanted level: poke STARTLV, tap through title, shoot the mission screen
set want {0 3 5 7}
set i 0
proc tick {} {
  global want i
  set st [peek 0xC3B5]
  if {$st == 0} { poke 0xC3BA [lindex $want $i]; tap }
  if {$st == 1} { after time 1 "shot [lindex $want $i]"; incr i; after time 2 { poke 0xC3B5 0 }; after time 2.5 { reset } }
  after time 6 tick
}
after time 12 tick
after time 120 exit
set speed 300
