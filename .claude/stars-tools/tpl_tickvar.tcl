# Tune-player tick gaps (50 Hz machine) while the computer plays level $env(LV) (1-based) in the attract mode
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set lv $env(LV)
array set adj {}; set gs 0; set gq 0; set gmin 99; set qk 0; set qs 0; set tk -1; set wsum 0; set wn 0; set wmax 0; set last -1; set cnt 0; set b21 0; set b30 0; set b40 0; set mx 0; set inlv 0
debug set_bp @AT_GO+5@ {} { reg A [expr {$::lv-1}] }
proc hit {} { global gs gq gmin tk last cnt b21 b30 b40 mx inlv qk qs
  if {[peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} {
    set t [machine_info time]
    if {$last >= 0} { set g [expr {($t-$last)*1000}]
      incr cnt; set gs [expr {$gs+$g}]; set gq [expr {$gq+$g*$g}]; if {$g < $gmin} { set gmin $g }
      if {$g > $mx} { set mx $g }
      if {$g > 21.0} { incr b21 }
      if {$g > 30.0} { incr b30 }
      if {$g > 40.0} { incr b40 } }
    set last $t; set tk $t; if {[peek 0xC356] > 0} { incr qk }; if {[peek 0xC3EA] != 0} { incr qs }; set ::adj([peek 0xC3EB]) 1
  } else { set last -1 } }
proc wv {} { global tk wsum wn wmax
  if {$tk >= 0 && [peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} { set w [expr {([machine_info time]-$tk)*1000}]
    if {$w >= 0 && $w < 40} { set wsum [expr {$wsum+$w}]; incr wn; if {$w > $wmax} { set wmax $w } } } }
debug set_bp @WAITVB@ {} { wv }
debug set_bp @SG.TICK@ {} { hit }

proc fin {} { global gs gq gmin qk qs ss_d lv cnt b21 b30 b40 mx wsum wn wmax
  set f [open "$ss_d/tickvar_L$env(VAR)_$lv.log" w]
  puts $f [format "gap min %.2f mean %.3f sd %.3f ms" $gmin [expr {$gs/$cnt}] [expr {sqrt($gq/$cnt-($gs/$cnt)*($gs/$cnt))}]]
  puts $f [format "level %d hz %d ticks-in-level %d  gaps>21ms %d  >30ms %d  >40ms %d  max %.1f ms  quake-ticks %d adj-nonzero %d adj-values %d work/frame avg %.1f max %.1f ms" $lv [peek 0xC39B] $cnt $b21 $b30 $b40 $mx $qk $qs [llength [array names ::adj]] [expr {$wn?$wsum/$wn:0}] $wmax]
  close $f; exit }
proc setv {} { if {[peek 0xC3B5] == 2 && [peek 0xC3E5] == 1} { poke 0xC45D $::env(VAR) } ; after time 0.5 setv }
after time 1 setv
set speed 300
after time 125 fin
