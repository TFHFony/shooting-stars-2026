set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots"
set lf [open "$d/model_psg.log" w]
proc psg {tag} { global lf; set s ""; for {set i 0} {$i < 14} {incr i} { append s [format "%02X " [debug read "PSG regs" $i]] }; puts $lf "$tag $s"; flush $lf }
after time 18 { keymatrixdown 3 0x02 }
after time 18.4 { keymatrixup 3 0x02 }
after time 22 { screenshot "$d/model1.png"; psg A }
after time 22.5 { psg B }
after time 23 { psg C }
after time 24 { keymatrixdown 0 0x04 }
after time 24.4 { keymatrixup 0 0x04 }
after time 27 { screenshot "$d/model2.png"; psg D }
after time 28 { close $lf; exit }
