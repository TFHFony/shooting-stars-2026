set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set f [open "$ss_d/tl2.log" w]
proc mark {n} { global f; puts $f [format "%.3f %s sptr %d" [machine_info time] $n [expr {[peek 0xC403]+256*[peek 0xC404]}]]; flush $f }
foreach {a n} {0x4090 TITLE 0x4941 LOADIMG 0x4701 PRINT_CENTER_SH 0x665C WAIT_FIRE_T 0x43BC PL_END 0x426B ATTRACT} {
  debug set_bp $a {} "mark $n"
}
after time 140 { close $f; exit }
set speed 300
