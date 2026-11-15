set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set last -1; set n 0; set got0 0; set got1 0
proc tap {} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" }
proc tick {} {
  global last n ss_d got0 got1
  set st [peek 0xC3B5]
  if {$st != $last} { set last $st; set n 0 } else { incr n }
  switch $st {
    0 { if {$n == 1} { poke 0xC3BA 19 }
        if {$n == 6} tap }
    5 { if {$n % 6 == 3} tap }
    1 { if {$n % 6 == 1 && $n > 6} tap }
    2 { if {$n == 2} { poke 0xC3E5 1 }
        set r [peek 0xC3F5]
        if {$n > 6 && $r == 0 && !$got0} { set got0 1; screenshot "$ss_d/shots/col_normal.png" }
        if {$n > 6 && $r == 1 && !$got1} { set got1 1; screenshot "$ss_d/shots/col_red.png" } }
  }
  after time 0.15 tick
}
after time 10 tick
after time 100 exit
set speed 100
