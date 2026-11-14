set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set mx 0
proc ss_log {m} { global ss_d; set f [open "$ss_d/winquiet.log" a]; puts $f $m; close $f }
proc chk {} { global mx; foreach r {8 9 10} { set v [expr {[debug read "PSG regs" $r] & 15}]; if {$v > $mx} { set mx $v } }; after time 0.02 chk }
set speed 300
after time 1 chk
after time 12 { ss_log "max PSG volume seen on A/B/C during 11 s of the win screen: $mx"; exit }
