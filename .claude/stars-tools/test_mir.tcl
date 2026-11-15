set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set n 0; set lvl 18
proc tap {} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" }
proc log {m} { global ss_d; set f [open "$ss_d/mir.log" a]; puts $f $m; close $f }
proc tick {} {
  global last n
  set st [peek 0xC3B5]
  if {$st != $last} { set last $st; set n 0 } else { incr n }
  switch $st {
    0 { if {$n == 1} { poke 0xC3BA $::lvl }
        if {$n == 6} tap }
    5 { if {$n % 6 == 3} tap }
    1 { if {$n % 6 == 1 && $n > 6} tap }
    2 { if {$n == 8} { log "start CXH [peek 0xC39D]"; keymatrixdown 8 0x10 }
        if {$n == 12} { log "after LEFT held CXH [peek 0xC39D]"; keymatrixup 8 0x10; keymatrixdown 8 0x80 }
        if {$n == 16} { log "after RIGHT held CXH [peek 0xC39D]" } }
  }
  after time 0.5 tick
}
after time 10 tick
after time 120 exit
set speed 100
