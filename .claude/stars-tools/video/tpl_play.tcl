# Plays the unmodified release ROM with REAL key presses: waits for one attract mode, starts a game and tries to
# finish it. The cart is steered from the game's RAM (look-ahead planner). Filled by run_video.py.
set tag {@TAG@}
set rec {@REC@}
set logf {@DIR@/log_@TAG@.txt}
set avi {@AVI@}
set seed @SEED@
set SINE {@SINETAB@}
proc log {m} { global logf; set f [open $logf a]; puts $f "[format %8.1f [machine_info time]] $m"; close $f }
proc b {a} { return [debug read memory $a] }
proc w {a} { return [expr {[b $a] + 256 * [b [expr {$a + 1}]]}] }
proc sw {a} { set v [w $a]; if {$v > 32767} { incr v -65536 }; return $v }

# ---------------- keys ----------------
set held 0
proc hold {d} {
  global held
  if {$d == $held} return
  if {$held == 1} { keymatrixup 8 0x10 } elseif {$held == 2} { keymatrixup 8 0x80 }
  if {$d == 1} { keymatrixdown 8 0x10 } elseif {$d == 2} { keymatrixdown 8 0x80 }
  set held $d
}
proc tap {} { keymatrixdown 8 0x01; after time 0.2 {keymatrixup 8 0x01} }

# ---------------- planner ----------------
set H 130
set prevdir 0
proc wave {path ph x0 sh flip} {
  global SINE
  if {$path == 0} { set a 0 } else {
    set h [expr {$ph >> 8}]
    if {$path == 1} { set a [lindex $SINE $h] } else {
      set a [expr {($h + 64) & 255}]
      if {$a & 128} { set a [expr {255 - $a}] }
      set a [expr {($a & 127) - 64}]
    }
    if {$sh > 0} { set a [expr {$a >> $sh}] }
  }
  if {$flip} { set a [expr {-$a}] }
  return [expr {($a + $x0) & 255}]
}
proc plan {} {
  global H prevdir
  binary scan [debug read_block memory @OBJ@ 64] cu* o
  set spd [w @LV_SPD@]; set rate [w @LV_RATE@]; set path [b @LV_PATH@]
  set mp [b @LV_MORPHP@]; set mm [b @LV_MMODE@]; set good [b @LV_GOOD@]; set ice [b @LV_ICE@]
  array set ev {}
  array set tx {}; array set tl {}
  set goods {}; set maxk 0
  for {set i 0} {$i < 4} {incr i} {
    lassign [lrange $o [expr {$i * 16}] [expr {$i * 16 + 11}]] act x0 yf y pl ph col bomb tim cx0 sh flip
    if {!$act} continue
    set y16 [expr {$y * 256 + $yf}]; set p [expr {$ph * 256 + $pl}]
    for {set k 1} {$k <= $H} {incr k} {
      incr y16 $spd
      set yy [expr {($y16 >> 8) & 255}]
      set p [expr {($p + $rate) & 65535}]
      if {$mp} {
        set tim [expr {($tim - 1) & 255}]
        if {$tim == 0} { set tim $mp; if {$mm == 1} { set col [expr {$col ^ 3}] } else { set col [expr {$col >= 2 ? 0 : $col + 1}] } }
      }
      set dy [expr {$yy - 173}]
      if {$dy < 0} continue
      if {$dy >= 18} break
      set x [wave $path $p $x0 $sh $flip]
      set g [expr {!$bomb && $col == $good}]
      lappend ev($k) $i $x $g
      if {$k > $maxk} { set maxk $k }
      if {$g} {
        if {![info exists tx($i)]} { set tx($i) $x; lappend goods $i }
        set tl($i) $k
      }
    }
  }
  if {$maxk == 0} {
    set c [expr {[w @CXL@] >> 8}]
    set d [expr {$c < 100 ? 2 : ($c > 140 ? 1 : 0)}]
    set prevdir $d; return $d
  }
  set cands {}
  foreach a $goods {
    lappend cands [list $a]
    foreach bb $goods { if {$bb != $a} { lappend cands [list $a $bb]
      foreach cc $goods { if {$cc != $a && $cc != $bb} { lappend cands [list $a $bb $cc] } } } }
  }
  foreach s {0 20 40 60 80 100 120 140 160 180 200 220 240} { lappend cands [list s $s] }
  lappend cands {s -1}
  set c0 [w @CXL@]; set v0 [sw @CVXL@]
  set vr [sw @V_CS@]; set vl [sw @V_NCS@]; set acc [sw @V_ACC@]; set fr [sw @V_FR@]; set vmax [sw @V_MAX@]; set vmin [sw @V_NMAX@]
  set best -1000000; set bd 0
  foreach cand $cands {
    set stat [expr {[lindex $cand 0] eq "s"}]
    set c $c0; set v $v0; set score 0.0; set first -1
    array unset done
    for {set k 1} {$k <= $maxk} {incr k} {
      set t -1
      if {$stat} { set t [lindex $cand 1] } else {
        foreach id $cand { if {![info exists done($id)] && $tl($id) >= $k} { set t $tx($id); break } }
      }
      set d 0
      if {$t >= 0} {
        set px [expr {$c / 256}]
        if {$ice} { set px [expr {($c + ($v * abs($v)) / (2 * $acc)) / 256}] }
        if {$t - $px > 2} { set d 2 } elseif {$px - $t > 2} { set d 1 }
      }
      if {$first < 0} { set first $d }
      if {!$ice} {
        set v [expr {$d == 1 ? $vl : ($d == 2 ? $vr : 0)}]
      } elseif {$d == 1} { set v [expr {$v - $acc < $vmin ? $vmin : $v - $acc}]
      } elseif {$d == 2} { set v [expr {$v + $acc < $vmax ? $v + $acc : $vmax}]
      } elseif {$v >= 0} { set v [expr {$v > $fr ? $v - $fr : 0}]
      } else { set v [expr {$v < -$fr ? $v + $fr : 0}] }
      incr c $v
      if {$v >= 0} { if {$c > 61695} { set c 61440; set v 0 } } elseif {$c < 0} { set c 0; set v 0 }
      if {[info exists ev($k)]} {
        set px [expr {$c >> 8}]
        foreach {id x g} $ev($k) {
          if {[info exists done($id)]} continue
          set off [expr {($x - $px + 11) & 255}]
          if {$off < 23} {
            set done($id) 1
            if {$g} { set score [expr {$score + 1000 - 3 * $k}] } else { set score [expr {$score - 5000 + 4 * $k}] }
          } elseif {!$g && ($off < 26 || $off > 253)} { set score [expr {$score - 15}] }
        }
      }
    }
    set score [expr {$score - 0.05 * abs(($c >> 8) - 120)}]
    if {$first == $prevdir} { set score [expr {$score + 1.5}] }
    if {$score > $best} { set best $score; set bd $first }
  }
  set prevdir $bd
  return $bd
}
set odd 0; set want 0
proc steer {} {
  global odd want
  if {[b @ATT@]} return
  set odd [expr {!$odd}]
  if {$odd} { if {[catch {plan} r]} { log "ERR $r"; set r 0 }; set want $r }
  set d $want
  if {$d && [b @REVF@]} { set d [expr {3 - $d}] }
  hold $d
}

# ---------------- flow ----------------
set phase boot; set last -1; set cnt 0; set sawdemo 0; set ending ""; set tune 0; set tuneend 0
proc onfire {} {
  global phase sawdemo seed ending
  if {$phase eq "boot"} { poke @V_RND@ [expr {$seed & 255}]; poke [expr {@V_RND@ + 1}] [expr {($seed >> 8) | 1}]; set phase attract; log "title, waiting for the demo"
  } elseif {$phase eq "attract" && $sawdemo} { set phase start; log "demo over, back at the title"; after time 4.0 {set ::phase game; log "START"; tap}
  } elseif {$phase eq "game" && $ending ne ""} { set phase done; log "back at the title after the game"; after time 20.0 finish }
}
proc finish {} { global rec; hold 0; if {$rec} { record stop }; log "END"; exit }
proc onname {} { log "name entry"; after time 1.5 {type "T"}; after time 2.0 {type "F"}; after time 2.5 {type "H"}; after time 3.5 {type "\r"} }
proc onvictory {} { global ending; set ending won; log "VICTORY score [w @SCORE@]" }
proc ontune {} { global tune; if {$tune == 0} { set tune 1; log "win tune starts" } }
proc tick {} {
  global phase last cnt sawdemo ending tune tuneend
  set st [b @STATE@]
  if {$st != $last} { set last $st; set cnt 0
    if {$st != 2} { hold 0 }
    if {$phase eq "attract" && $st == 2 && [b @ATT@]} { set sawdemo 1; log "demo level [expr {[b @LEVEL@] + 1}]" }
    if {$phase eq "game" && $st == 3} {
      set r [b @RESULT@]
      log "level [expr {[b @LEVEL@] + 1}] result $r got [b @GOT@] timeleft [b @TIMELEFT@] lives [b @LIVES@] score [w @SCORE@]"
      if {$r == 3} { set ending lost; log "GAME OVER" }
    }
  } else { incr cnt }
  if {$phase eq "game"} {
    # cnt counts 0.1 s steps in the current state
    if {$st == 1 && $cnt == 40} tap
    if {$st == 5 && ($cnt == 90 || ($cnt > 90 && $cnt % 60 == 0 && $cnt >= 150))} tap
    if {$st == 4 && ($ending ne "won" || ($tune == 2 && [machine_info time] > $tuneend + 5)) && $cnt >= 200 && $cnt % 40 == 0} tap
  }
  # on the win screen: let the whole tune play before fire is pressed
  if {$tune == 1 && ![b @PLAYING@]} { set tune 2; set tuneend [machine_info time]; log "win tune finished"; after time 2.5 tap }
  if {[machine_info time] > 3000} { log "timeout"; finish }
  after time 0.1 tick
}
debug set_bp @READ_DIR@ {} steer
debug set_bp @WAIT_FIRE_T@ {} onfire
debug set_bp @KEYIN@ {} { if {$::phase eq "game"} onname }
debug set_bp @VICTORY@ {} onvictory
debug set_bp @SONG_START_WIN@ {} ontune
after time 0.1 tick
# the renderer only exists after the script has run, so recording starts a moment later
proc go {} {
  global rec avi
  if {$rec} { if {[catch {record start -triplesize $avi} r]} { log "ERR record: $r"; exit }; log "recording: $r" }
  set throttle off
}
after realtime 1 go
