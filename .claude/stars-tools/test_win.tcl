set speed 300
set frameskip 0
after time 8 { screenshot "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots/win_a.png" }
after time 12 { keymatrixdown 8 0x01 }
after time 12.5 { keymatrixup 8 0x01 }
after time 14 { screenshot "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/shots/win_b.png" }
after time 16 { exit }
