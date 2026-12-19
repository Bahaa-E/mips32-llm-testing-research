probe:
	andi	$t9, $4, 2048
	andi	$2, $4, 2047
	subu	$2, $2, $t9
	jr	$ra
	nop
