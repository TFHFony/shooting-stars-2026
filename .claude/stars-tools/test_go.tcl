set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
proc shot {n} { global ss_d; screenshot "$ss_d/shots/go_$n.png" }
proc log {m} { global ss_d; set f [open "$ss_d/go.log" a]; puts $f "[format %.1f [machine_info time]] $m"; close $f }
proc key {row bit} { keymatrixdown $row $bit; after time 0.15 "keymatrixup $row $bit" }
set last -1; set cnt 0; set n 0
proc tick {} {
  global last cnt n
  set st [peek 0xC3B5]
  if {$st != $last} { set last $st; set cnt 0; log "state $st level [expr {[peek 0xC396]+1}] lives [peek 0xC397]" } else { incr cnt }
  if {$st == 0 && $cnt == 12} { key 8 0x01 }
  if {$st == 1 && $cnt == 4} { key 8 0x01 }
  if {$st == 2} {
    if {$cnt == 2} { poke 0xC397 1; poke 0xC399 6 }
    if {$cnt >= 4 && $cnt % 2 == 0 && $n < 5} { shot "hud$n"; incr n }
  }
  if {$st == 3 && $cnt == 6} { shot panel }
  if {$st == 3 && $cnt == 12} { key 8 0x01 }
  after time 0.5 tick
}
after time 12 tick
after time 60 exit
set speed 300
