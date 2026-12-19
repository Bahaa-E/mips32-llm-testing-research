probe:
	slt	$t9, $4, $5
	move	$2, $5
	movn	$2, $4, $t9
	slt	$t9, $6, $2
	slt	$3, $5, $4
	movn	$5, $4, $3
	slt	$3, $5, $6
	movn	$6, $2, $t9
	movn	$6, $5, $3
	move	$2, $6
	jr	$ra
	nop
