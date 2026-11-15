set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set n 0
proc tap {} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" }
proc log {m} { global ss_d; set f [open "$ss_d/l20.log" a]; puts $f $m; close $f }
proc tick {} {
  global last n
  set st [peek 0xC3B5]
  if {$st != $last} { set last $st; set n 0 } else { incr n }
  switch $st {
    0 { if {$n == 1} { poke 0xC3BA 20 }
        if {$n == 6} tap }
    5 { if {$n % 6 == 3} tap }
    1 { if {$n % 6 == 1 && $n > 6} tap }
    2 { if {$n == 2} { poke 0xC3E5 1 }
        log "n $n REVF [peek 0xC3F5] got [peek 0xC398] CXH [peek 0xC39D]" }
  }
  after time 0.5 tick
}
after time 10 tick
after time 150 exit
set speed 300
