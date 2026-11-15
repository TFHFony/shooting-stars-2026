# plays through all 18 levels quickly (GOT poked); screenshots mission / play for the overview sheets
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set ss_last -1; set ss_n 0
proc ss_shot {n} { global ss_d; screenshot "$ss_d/shots/$n.png" }
proc ss_tap {} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" }
proc ss_tick {} {
  global ss_last ss_n
  set st [peek 0xC3B5]; set lv [peek 0xC396]
  if {$st != $ss_last} { set ss_last $st; set ss_n 0 } else { incr ss_n }
  switch $st {
    0 { if {$ss_n == 1} { poke 0xC3BA 0 }
        if {$ss_n == 4} { ss_tap } }
    5 { if {$ss_n % 6 == 3} { ss_tap } }
    1 { if {$ss_n == 6} { ss_shot "m[format %02d $lv]" }
        if {$ss_n % 6 == 1 && $ss_n > 6} { ss_tap } }
    2 { if {$ss_n == 12} { ss_shot "pb[format %02d $lv]" }
        if {$ss_n == 14} { poke 0xC398 99 } }
  }
  after time 0.5 ss_tick
}
set speed 300
proc fill {} { for {set a 0xE300} {$a < 0xF200} {incr a} { poke $a 0xA5 } }
proc scan {} {
  global ss_d
  set low 0xF200
  for {set a 0xE300} {$a < 0xF200} {incr a} { if {[peek $a] != 0xA5} { set low $a; break } }
  set f [open "$ss_d/stack.log" w]; puts $f "t=[machine_info time] lowest touched [format %04X $low] state [peek 0xC3B5] level [peek 0xC396]"; close $f
  after time 5 scan
}
after time 11 fill
after time 12 scan
after time 10 ss_tick
after time 900 { exit }
