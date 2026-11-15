proc tap {} { keymatrixdown 8 0x01; after time 0.3 "keymatrixup 8 0x01" }
set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots"
after time 14 { poke 0xC3BA 17 }
after time 15 tap
after time 20 tap
after time 25 tap
after time 30 tap
after time 36 { screenshot "$d/ud1.png" }
after time 39 { screenshot "$d/ud2.png" }
after time 43 { screenshot "$d/ud3.png" }
after time 45 exit
set speed 100
