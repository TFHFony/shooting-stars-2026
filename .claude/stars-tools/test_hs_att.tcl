set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set cnt 0; set n 0
proc log {m} { global d; set f [open "$d/hsatt.log" a]; puts $f "[format %.1f [machine_info time]] $m"; close $f }
proc tick {} { global last cnt n d
  set st [peek 0xC3B5]; set a [peek 0xC3E5]
  if {$st != $last} { set last $st; set cnt 0; log "state $st att $a" } else { incr cnt }
  if {$st == 5 && ($cnt == 4 || $cnt == 30)} { incr n; screenshot "$d/shots/hsatt_$n.png"; log "shot $n" }
  after time 0.5 tick }
after time 5 tick
after time 100 exit
set speed 300
