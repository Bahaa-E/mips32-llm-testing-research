probe:
	subu	$2, $4, $5
	slt	$t9, $4, $5
	subu	$3, $5, $4
	movn	$2, $3, $t9
	jr	$ra
	nop
