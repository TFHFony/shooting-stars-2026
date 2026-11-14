after time 8 {
  set f [open "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools/biosfont.bin" wb]
  set l {}
  for {set i 0} {$i < 512} {incr i} { lappend l [peek [expr {0xC080 + $i}]] }
  puts -nonewline $f [binary format c* $l]
  close $f
  exit
}
