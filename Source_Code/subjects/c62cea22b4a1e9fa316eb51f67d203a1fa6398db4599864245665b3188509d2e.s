probe:
 sra $t0,$a0,31
 xor $a0,$a0,$t0
 subu $v0,$a0,$t0
 sra $t1,$a1,31
 xor $a1,$a1,$t1
 subu $a1,$a1,$t1
p_loop:
 beq $a1,$zero,p_end
 nop
 divu $v0,$a1
 move $v0,$a1
 mfhi $a1
 b p_loop
 nop
p_end:
 jr $ra
 nop