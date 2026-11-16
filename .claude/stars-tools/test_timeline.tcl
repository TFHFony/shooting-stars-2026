# per-routine time shares inside the game loop (demo level $env(LV)), emulated time in ms
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set lv $env(LV)
set tag "x"; if {[info exists env(TAG)]} { set tag $env(TAG) }
debug set_bp 0x42B2 {} { reg A [expr {$::lv-1}] }
set pn ""; set pt 0
array set sum {}; array set mx {}; array set cn {}
proc ev {name} { global pn pt sum mx cn
  if {[peek 0xC3B5] != 2 || [peek 0xC3E5] != 1} { set pn ""; return }
  set t [machine_info time]
  if {$pn ne "" && $pn ne "WAITVB"} { set d [expr {($t-$pt)*1000}]
    if {![info exists sum($pn)]} { set sum($pn) 0; set mx($pn) 0; set cn($pn) 0 }
    set sum($pn) [expr {$sum($pn)+$d}]; incr cn($pn); if {$d > $mx($pn)} { set mx($pn) $d } }
  set pn $name; set pt $t }
foreach {n a} {WAITVB 0x6261 SPR_UPDATE 0x456E ATT_AI 0x695C QUAKE_STEP 0x69E6 MOVE_CART 0x62AE CART_SPRITES 0x6373 UPDATE_OBJS 0x64A6 SPAWN_OBJ 0x63A2 HUD_UPDATE 0x66F3 PL_CK2 0x43F5} {
  debug set_bp $a {} "ev $n" }
proc fin {} { global ss_d lv sum mx cn
  set f [open "$ss_d/timeline_L$lv.log" w]
  foreach n [lsort [array names sum]] { puts $f [format "%-14s n %5d avg %.2f max %.2f ms (time until the next event)" $n $cn($n) [expr {$sum($n)/$cn($n)}] $mx($n)] }
  close $f; exit }
set speed 300
after time 95 fin
