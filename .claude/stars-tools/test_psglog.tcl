# logs every PSG register write (register, value) for 70 s: old and new ROM must give the same sequence
set ::log {}; set ::r 0
debug set_watchpoint write_io 0xA0 {} { set ::r $::wp_last_value }
debug set_watchpoint write_io 0xA1 {} { lappend ::log "$::r $::wp_last_value" }
after time 200 { set f [open $::env(OUT) w]; foreach l $::log { puts $f $l }; close $f; exit }
set speed 300
