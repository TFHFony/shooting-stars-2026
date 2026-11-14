# plays through all levels quickly: pokes GOT to win each level; screenshots mission / play / panel
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set ss_last -1; set ss_n 0; set ss_ticks 0
proc ss_shot {n} { global ss_d; screenshot "$ss_d/shots/$n.png" }
proc ss_tap {} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" }
proc ss_log {m} { global ss_d; set f [open "$ss_d/test2.log" a]; puts $f $m; close $f }
proc ss_tick {} {
  global ss_last ss_n
  set st [peek 0xC3B5]; set lv [peek 0xC396]
  if {$st != $ss_last} { set ss_last $st; set ss_n 0; ss_log "state $st level $lv lives [peek 0xC397]" } else { incr ss_n }
  switch $st {
    0 { if {$ss_n == 12} { ss_shot "title" }
        if {$ss_n == 14} { ss_tap } }
    1 { if {$ss_n == 4} { ss_shot "m[format %02d $lv]"; ss_tap } }
    2 { if {$ss_n == 8} { ss_shot "pa[format %02d $lv]" }
        if {$ss_n == 12} { ss_shot "pb[format %02d $lv]" }
        if {$ss_n == 14} { poke 0xC398 99 } }
    3 { if {$ss_n == 3} { ss_shot "w[format %02d $lv]" } }
    4 { if {$ss_n == 4} { ss_shot "victory"; ss_tap } }
  }
  after time 0.5 ss_tick
}
set speed 300
after time 10 ss_tick
after time 400 { exit }
