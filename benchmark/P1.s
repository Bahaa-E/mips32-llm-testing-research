probe:
	slt	$t9, $4, $6
	movn	$6, $4, $t9
	slt	$t9, $4, $5
	movn	$6, $5, $t9
	move	$2, $6
	jr	$ra
	nop
