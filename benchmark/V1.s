probe:
	addiu	$2, $zero, 0
	blez	$5, ref_bb12_2
	nop
ref_bb12_1:
	lw	$t9, 0($4)
	addu	$2, $t9, $2
	addiu	$4, $4, 4
	addiu	$5, $5, -1
	bnez	$5, ref_bb12_1
	nop
ref_bb12_2:
	jr	$ra
	nop
