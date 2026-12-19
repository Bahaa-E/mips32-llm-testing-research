probe:
	sltu	$t9, $4, $5
	sltu	$2, $5, $4
	subu	$2, $2, $t9
	jr	$ra
	nop
