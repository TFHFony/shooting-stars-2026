set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set n 0; set t0 -1; set x1 0; set y40 -1; set y160 -1
proc ss_log {m} { global ss_d; set f [open "$ss_d/@LOG@" a]; puts $f $m; close $f }
proc tap {} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
proc tick {} {
  global n t0 x1 y40 y160
  incr n
  set st [peek 0xC3B5]
  if {$n == 700} { poke 0xC3BA @LV@ }
  if {$n >= 900 && $n % 60 == 0 && ($st == 0 || $st == 1)} { tap }
  if {$st == 2} {
    if {$t0 < 0} { set t0 $n; ss_log "play starts at tick $n hz=[peek 0xC39B]" }
    set rel [expr {$n - $t0}]
    if {$rel == 20} { keymatrixdown 8 0x80; set x1 [peek 0xC39D] }
    if {$rel == 70} { keymatrixup 8 0x80; ss_log "cart moved [expr {[peek 0xC39D] - $x1}] px in 0.50 s (x $x1 -> [peek 0xC39D])" }
    if {[peek 0xC300] == 1} {
      set y [peek 0xC303]
      if {$y40 < 0 && $y >= 40} { set y40 $n }
      if {$y40 >= 0 && $y160 < 0 && $y >= 160} { set y160 $n; ss_log "object fell y40->y160 in [expr {($n - $y40)*0.01}] s" }
    }
    if {$rel > 400} { exit }
  }
  after time 0.01 tick
}
set speed 300
after time 0.5 tick
after time 60 { exit }
