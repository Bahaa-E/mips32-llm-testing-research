probe:
	addu	$t9, $5, $4
	slti	$3, $t9, 0
	lui	$2, 32767
	ori	$2, $2, 65535
	movz	$2, $t9, $3
	or	$6, $5, $4
	slti	$6, $6, 0
	movn	$2, $t9, $6
	lui	$t9, 32768
	move	$6, $2
	movz	$6, $t9, $3
	and	$t9, $5, $4
	slti	$t9, $t9, 0
	movn	$2, $6, $t9
	jr	$ra
	nop
