# high score test: level 12 by the bot -> bonus screen, then forced game over with a high score -> name entry -> table
set d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set ::p3 0; set last -1; set cnt 0; set shot 0; set phase 0
proc tap {} { keymatrixdown 8 0x01; after time 0.2 "keymatrixup 8 0x01" }
proc key {row bit} { keymatrixdown $row $bit; after time 0.2 "keymatrixup $row $bit" }
proc ret {} { keymatrixdown 7 0x80; after time 0.2 "keymatrixup 7 0x80" }
proc log {m} { global d; set f [open "$d/hs.log" a]; puts $f "[format %.1f [machine_info time]] $m"; close $f }
proc score {} { return [expr {[peek 0xC519]+256*[peek 0xC51A]}] }
proc tick {} {
  global last cnt shot phase d
  set st [peek 0xC3B5]; set lv [peek 0xC396]
  if {$st != $last} { set last $st; set cnt 0; log "state $st level [expr {$lv+1}] lives [peek 0xC397] score [score] hspos [peek 0xC51B]" } else { incr cnt }
  switch $st {
    0 { if {$cnt == 12} { poke 0xC3BA 11 }
        if {$cnt == 13} tap }
    1 { if {$cnt == 4} { tap } }
    2 { poke 0xC3E5 1
        if {$lv >= 12 && $phase == 0} { set phase 1; poke 0xC519 0x70; poke 0xC51A 0x17; poke 0xC397 1; poke 0xC399 0; log "forced: score [score]" } }
    3 { if {$cnt == 8} { tap } }
    5 { if {$cnt == 6 && $phase == 0} { screenshot "$d/shots/hs_bonus_mid.png" }
    if {$cnt == 2} { incr shot; screenshot "$d/shots/hs_$shot.png"; log "shot $shot score [score]" }
        if {$cnt == 8 && $phase == 2} { key 2 0x40 }
        if {$cnt == 9 && $phase == 2} { key 2 0x80 }
        if {$cnt == 10 && $phase == 2} { key 0 0x02 }
        if {$cnt == 11 && $phase == 2} { screenshot "$d/shots/hs_typed.png" }
        if {$cnt == 12 && $phase == 2} { ret; set phase 3 }
        if {$phase == 3} { incr ::p3; if {$::p3 == 4} { set f [open "$d/hs.log" a]; for {set i 0} {$i < 25} {incr i} { puts -nonewline $f "[format %02X [peek [expr {0xC500+$i}]]] " }; puts $f ""; close $f; screenshot "$d/shots/hs_table.png" }; if {$::p3 == 9} { tap } }
        if {$cnt == 3 && $phase == 1} { set phase 2 }
        if {$cnt == 6 && $phase == 0} { tap } }
  }
  after time 0.5 tick
}
after time 10 tick
after time 900 { set f [open "$d/hs.log" a]; for {set i 0} {$i < 25} {incr i} { puts -nonewline $f "[format %02X [peek [expr {0xC500+$i}]]] " }; puts $f ""; close $f; exit }
set speed 300

