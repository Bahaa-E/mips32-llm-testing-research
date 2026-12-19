probe:
 and $v0,$a0,$a1
 xor $t0,$a0,$a1
 sra $t0,$t0,1
 addu $v0,$v0,$t0
 jr $ra
 nop