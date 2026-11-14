set frameskip 0
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set on 0; set n 0
proc shot {i} { global ss_d; screenshot "$ss_d/shots/intro2_[format %02d $i].png" }
proc tick {} {
  global on n
  if {!$on} {
    if {([vdpreg 1] & 0x40) && [vdpreg 2] == 0x3F} { set on 1; set n 0 }
  }
  if {$on} {
    if {$n < 5 || $n % 12 == 0} { shot $n }
    incr n
  }
  after time 0.017 tick
}
after time 1 tick
after time 16 { exit }
