# debug: sample the CPU while the ROM boots
set f [open $::env(OUT) w]
set ::n 0
proc samp {} {
  puts $::f [format "t=%.2f PC %04X SP %04X HL %04X DE %04X BC %04X A %02X IY %04X" [machine_info time] [reg PC] [reg SP] [reg HL] [reg DE] [reg BC] [reg A] [reg IY]]
  flush $::f
  incr ::n
  if {$::n > 40} { close $::f; exit }
  after time 0.1 samp
}
after time 1 samp
set speed 300
