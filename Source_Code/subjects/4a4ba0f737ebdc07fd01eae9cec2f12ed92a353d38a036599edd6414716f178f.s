probe:
 subu $t0,$zero,$a1
 srlv $t1,$a0,$t0
 sllv $v0,$a0,$a1
 or $v0,$v0,$t1
 jr $ra
 nop