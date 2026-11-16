# jumps into the victory screen at 30 s and logs the PSG writes (reg, value) from then on until 110 s
set ::log {}; set ::r 0; set ::on 0
debug set_watchpoint write_io 0xA0 {} { set ::r $::wp_last_value }
debug set_watchpoint write_io 0xA1 {} { if {$::on} { lappend ::log "$::r $::wp_last_value" } }
after time 30 { set ::on 1; reg SP 0xF300; reg PC $::env(VADDR) }
after time 110 { set f [open $::env(OUT) w]; foreach l $::log { puts $f $l }; close $f; exit }
set speed 300
