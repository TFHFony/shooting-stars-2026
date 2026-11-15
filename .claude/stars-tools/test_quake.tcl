# AI bot (ATT flag poked while playing) plays levels 13..16; log result per level, shots during play
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set cnt 0
proc tap {} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
proc log {m} { global ss_d; set f [open "$ss_d/quake.log" a]; puts $f $m; close $f }
proc tick {} {
  global last cnt ss_d
  set st [peek 0xC3B5]; set lv [peek 0xC396]
  if {$st != $last} { set last $st; set cnt 0
    log "state $st level [expr {$lv+1}] lives [peek 0xC397] result [peek 0xC3AC] got [peek 0xC398] timeleft [peek 0xC399]" } else { incr cnt }
  switch $st {
    0 { if {$cnt == 12} { poke 0xC3BA 12 }
        if {$cnt == 14} tap }
    1 { if {$cnt == 4} { tap } }
    2 { poke 0xC3E5 1
        if {$cnt == 10 || $cnt == 14} { screenshot "$ss_d/shots/q[expr {$lv+1}]_$cnt.png" } }
  }
  after time 0.5 tick
}
after time 10 tick
after time 700 exit
set speed 300
