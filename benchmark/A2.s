probe:
	and	$t9, $5, $4
	xor	$2, $5, $4
	sra	$2, $2, 1
	addu	$2, $2, $t9
	jr	$ra
	nop
