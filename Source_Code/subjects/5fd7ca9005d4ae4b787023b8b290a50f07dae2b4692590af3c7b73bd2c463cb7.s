probe:
 sltu $t0,$a0,$a1
 sltu $v0,$a1,$a0
 subu $v0,$v0,$t0
 jr $ra
 nop