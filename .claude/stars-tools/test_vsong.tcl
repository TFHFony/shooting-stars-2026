set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set n 0; set vn 0; set sent 0
proc ss_log {m} { global ss_d; set f [open "$ss_d/vsong.log" a]; puts $f $m; close $f }
proc psg {r} { return [debug read "PSG regs" $r] }
proc tick {} {
  global n vn sent
  incr n
  set st [peek 0xC3B5]
  if {$n == 700} { poke 0xC3BA 11 }
  if {$n >= 900 && $n % 60 == 0 && ($st == 0 || $st == 1)} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
  if {$st == 2 && !$sent && [peek 0xC399] < 59} { poke 0xC398 99; set sent 1 }
  if {$st == 4} {
    incr vn
    if {$vn % 50 == 0 && $vn <= 600} { ss_log [format "victory +%.1fs vols A,B,C = %d,%d,%d mixer %02X" [expr {$vn*0.01}] [expr {[psg 8]&15}] [expr {[psg 9]&15}] [expr {[psg 10]&15}] [psg 7]] }
    if {$vn == 700} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
    if {$vn > 700 && $vn % 50 == 0 && $vn < 900} { ss_log "after fire: state [peek 0xC3B5] vols [expr {[psg 8]&15}],[expr {[psg 9]&15}],[expr {[psg 10]&15}] mixer [format %02X [psg 7]]" }
    if {$vn > 900} { exit }
  } elseif {$vn > 0} {
    if {$n % 50 == 0} { ss_log "state [peek 0xC3B5] vols [expr {[psg 8]&15}],[expr {[psg 9]&15}],[expr {[psg 10]&15}]" }
  }
  after time 0.01 tick
}
set speed 300
after time 0.5 tick
after time 90 { exit }
