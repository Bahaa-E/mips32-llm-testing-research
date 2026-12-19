probe:
 addu $v0,$a0,$a1
 xor $t0,$a0,$v0
 xor $t1,$a1,$v0
 and $t0,$t0,$t1
 bgez $t0,p_end
 nop
 lui $v0,0x8000
 bltz $a0,p_end
 nop
 nor $v0,$v0,$zero
p_end:
 jr $ra
 nop