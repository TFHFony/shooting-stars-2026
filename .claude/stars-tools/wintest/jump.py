# normal game: title -> START at level 21 -> the level is forced won -> real panel, bonus and win screen; records the
# win screen (jump.avi) and logs the palette split timing (jump.txt)
import os, re, subprocess, sys
here=os.path.dirname(os.path.abspath(__file__)); h=here.replace(os.sep,'/')
sym={}
for l in open(os.path.join(here,'game.sym')):
    m=re.match(r'(\S+): EQU 0x([0-9A-Fa-f]+)',l)
    if m: sym[m.group(1)]=int(m.group(2),16)
tcl='''set out [open {@H@/jump.txt} w]
set n 0; set step 0; set pn 0; set t0 0; set lastv 0; set polled 1
proc regs {} { set s {}; foreach r {0 1 2 8 9 18 19 23 25} { append s " R$r=[debug read {VDP regs} $r]" }; return $s }
proc pl {tag} { global pn t0 lastv out; if {$pn < 1 || $pn > 12 && ($pn < 400 || $pn > 406)} return; set t [machine_info time]; puts $out [format "%d %-9s since-irq %7.0f us  since-loop %7.0f us" $pn $tag [expr {($t-$lastv)*1e6}] [expr {($t-$t0)*1e6}]] }
debug set_bp @WAIT_FIRE_T@ {} { if {$::step == 0} { set ::step 1; poke @STARTLV@ 20; after time 1.0 watch } }
proc tapk {} { keymatrixdown 8 1; after time 0.3 {keymatrixup 8 1} }
proc watch {} {
  if {$::step >= 3} return
  set st [debug read memory @STATE@]
  if {$st == 2 && ![debug read memory @ATT@]} { set ::step 2; after time 2.0 { poke @GOT@ 99 } } elseif {[incr ::n] % 3 == 0 && ($st != 0 || [machine_info time] > 14)} tapk
  after time 1.0 watch
}
debug set_bp @VICTORY@ {} { if {$::step == 2} { set ::step 3; keymatrixup 8 1; puts $::out "victory:[regs]"; record start -doublesize {@H@/jump.avi}; arm; after time 19 tapk; after time 33 { screenshot -raw -doublesize {@H@/table.png} }; after time 34 { record stop; close $::out; exit } } }
debug set_bp @KEYIN@ {} { if {$::step == 3} { set ::step 4; after time 1.5 {type "T"}; after time 2.0 {type "F"}; after time 2.5 {type "H"}; after time 3.5 {type "\r"} } }
proc arm {} {
  debug set_bp 0x38 {} { if {$::pn > 0} { set ::lastv [machine_info time]; pl "irq S0=[debug read {VDP status regs} 0]" } }
  debug set_bp @VIC_LOOP@ {} { incr ::pn; set ::t0 [machine_info time]; set ::polled 0; pl loop }
  debug set_bp @SETPAL_VICTORY@ {} { pl upperpal }
  debug set_bp @VIC_POLL@ {} { if {!$::polled} { set ::polled 1; pl poll } }
  debug set_bp @VIC_LOWPAL@ {} { pl lowpal; if {$::pn == 10 || $::pn == 402} { puts $::out [regs] } }
}
proc go {} { set throttle off }
after realtime 1 go
after realtime 95 { puts $::out "timeout step $::step"; close $::out; exit }
'''.replace('@H@',h)
tcl=re.sub(r'@(\w+)@',lambda m:'0x%X'%sym[m.group(1)],tcl)
open(os.path.join(here,'jump.tcl'),'w').write(tcl)
p=subprocess.run([r'C:\Program Files\openMSX\openmsx.exe','-machine','Panasonic_FS-A1','-cart',os.path.join(here,'game.rom'),'-romtype','ASCII16','-script',os.path.join(here,'jump.tcl')],capture_output=True,timeout=100)
print('exit',p.returncode,p.stderr[-500:])
