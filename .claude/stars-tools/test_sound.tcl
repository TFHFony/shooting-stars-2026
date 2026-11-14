# logs PSG registers: mission music, falling whistles, catch pling, wrong-star buzz, bomb
set ss_d "F:/MSX Projects/Shooting Stars 2026/.claude/stars-tools"
set ss_last -1; set ss_n 0; set ss_log_left 0; set ss_tag ""
proc ss_log {m} { global ss_d; set f [open "$ss_d/sound.log" a]; puts $f $m; close $f }
proc psg {r} { return [debug read "PSG regs" $r] }
proc regs {} { return [format "A=%02X%02X B=%02X%02X C=%02X%02X N=%02X mix=%02X vol=%d,%d,%d" [psg 1] [psg 0] [psg 3] [psg 2] [psg 5] [psg 4] [psg 6] [psg 7] [psg 8] [psg 9] [psg 10]] }
proc force {shape col} {
  set cx [peek 0xC39D]
  poke 0xC300 1; poke 0xC301 $cx; poke 0xC309 $cx; poke 0xC302 0; poke 0xC303 174
  poke 0xC304 0; poke 0xC305 0; poke 0xC306 $col; poke 0xC307 $shape
}
proc ss_tick {} {
  global ss_last ss_n ss_log_left ss_tag
  set st [peek 0xC3B5]
  if {$st != $ss_last} { set ss_last $st; set ss_n 0; ss_log "== state $st" } else { incr ss_n }
  switch $st {
    0 { if {$ss_n == 8} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" } }
    1 { if {$ss_n >= 40 && $ss_n < 140 && $ss_n % 4 == 0} { ss_log "mission n=$ss_n [regs]" }
        if {$ss_n == 150} { keymatrixdown 8 0x01; after time 0.25 "keymatrixup 8 0x01" } }
    2 { if {$ss_n == 100 || $ss_n == 110 || $ss_n == 120} { ss_log "fall n=$ss_n [regs] objs=[peek 0xC300],[peek 0xC310] y=[peek 0xC303],[peek 0xC313]" }
        if {$ss_n == 140} { force 0 0; set ss_log_left 18; set ss_tag "PLING" }
        if {$ss_n == 220} { force 0 3; set ss_log_left 22; set ss_tag "WRONGSTAR" }
        if {$ss_n == 320} { force 1 3; set ss_log_left 50; set ss_tag "BOMB" }
        if {$ss_n == 420} { ss_log "done"; peek 0 }
        if {$ss_log_left > 0} { incr ss_log_left -1; if {$ss_n % 2 == 0 || $ss_tag != "BOMB"} { ss_log "$ss_tag n=$ss_n got=[peek 0xC398] time=[peek 0xC399] [regs]" } }
      }
  }
  after time 0.02 ss_tick
}
set speed 300
after time 10 { poke 0xC3BA 2 }
after time 10 ss_tick
after time 120 { exit }
