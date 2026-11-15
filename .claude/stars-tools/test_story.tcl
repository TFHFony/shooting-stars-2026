proc tap {} { keymatrixdown 8 0x01; after time 0.3 "keymatrixup 8 0x01" }
set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots"
after time 14 tap
after time 18 { screenshot "$d/story_start.png" }
after time 20 tap
after time 24 { screenshot "$d/story_lvl.png" }
after time 25 exit
set speed 100
