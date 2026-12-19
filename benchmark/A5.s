probe:
	sllv	$t9, $4, $5
	negu	$2, $5
	srlv	$2, $4, $2
	or	$2, $t9, $2
	jr	$ra
	nop
