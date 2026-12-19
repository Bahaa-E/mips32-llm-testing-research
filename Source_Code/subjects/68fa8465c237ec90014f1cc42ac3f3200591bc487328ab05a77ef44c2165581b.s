probe:
 addu $v0,$a0,$a1
 xor $t0,$a0,$a1
 bltz $t0,p_end
 nop
 xor $t1,$a0,$v0
 bgez $t1,p_end
 nop
 sra $t0,$a0,31
 li $v0,0x7fffffff
 xor $v0,$v0,$t0
p_end:
 jr $ra
 nop