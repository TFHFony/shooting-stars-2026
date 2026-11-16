# Tune-player tick gaps (50 Hz machine) while the computer plays level $env(LV) (1-based) in the attract mode
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set lv $env(LV)
set last -1; set cnt 0; set b21 0; set b30 0; set b40 0; set mx 0; set inlv 0
debug set_bp 0x42B2 {} { reg A [expr {$::lv-1}] }
proc hit {} { global last cnt b21 b30 b40 mx inlv
  if {[peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} {
    set t [machine_info time]
    if {$last >= 0} { set g [expr {($t-$last)*1000}]
      incr cnt
      if {$g > $mx} { set mx $g }
      if {$g > 21.0} { incr b21 }
      if {$g > 30.0} { incr b30 }
      if {$g > 40.0} { incr b40 } }
    set last $t
  } else { set last -1 } }
debug set_bp 0x4F43 {} { hit }
proc fin {} { global ss_d lv cnt b21 b30 b40 mx
  set f [open "$ss_d/tickgap_L$lv.log" w]
  puts $f [format "level %d hz %d ticks-in-level %d  gaps>21ms %d  >30ms %d  >40ms %d  max %.1f ms" $lv [peek 0xC39B] $cnt $b21 $b30 $b40 $mx]
  close $f; exit }
set speed 300
after time 125 fin
