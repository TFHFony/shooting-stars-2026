set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots"
set lf [open "$d/model_ticks.log" w]
set ::n 0
debug set_bp @SG.TICK@ {} { incr ::n }
proc samp {} { global lf; puts $lf "[format %.2f [machine_info time]] $::n"; flush $lf; after time 0.1 samp }
after time 17.9 samp
after time 18 { keymatrixdown 3 0x02 }
after time 18.4 { keymatrixup 3 0x02 }
after time 21 { keymatrixdown 0 0x04 }
after time 21.4 { keymatrixup 0 0x04 }
after time 25 { close $lf; exit }
