# AI bot (ATT flag set while playing) plays levels 1.. in a row; lives topped up; every attempt is logged
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set tag $env(BOTTAG); set off $env(BOTOFF)
set last -1; set cnt 0
proc tap {} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
proc log {m} { global ss_d tag; set f [open "$ss_d/botlv_$tag.log" a]; puts $f $m; close $f }
proc tick {} {
  global last cnt off
  set st [peek @STATE@]; set lv [peek @LEVEL@]
  if {$st != $last} { set last $st; set cnt 0
    if {$st == 3} { log "level [expr {$lv+1}] result [peek @RESULT@] got [peek @GOT@] timeleft [peek @TIMELEFT@] lives [peek @LIVES@]" }
    if {$st == 1} { poke @LIVES@ 9 } } else { incr cnt }
  switch $st {
    0 { if {$cnt == $off} { poke @STARTLV@ 0 }
        if {$cnt == $off+1} tap }
    1 { if {$cnt == 4} { tap } }
    4 { if {$cnt == 40 || $cnt == 60} { tap } }
    5 { if {$cnt == 6 && [peek @LEVEL@] != 21} { tap } }
    2 { poke @ATT@ 1 }
  }
  after time 0.5 tick
}
after time 10 tick
after time 3000 { log "end"; exit }
set throttle off
