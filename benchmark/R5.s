probe:
	addiu	$2, $zero, 0
	blez	$6, ref_bb28_2
	nop
ref_bb28_1:
	lw	$t9, 0($5)
	lw	$3, 0($4)
	xor	$t9, $3, $t9
	sltiu	$t9, $t9, 1
	addu	$2, $2, $t9
	addiu	$4, $4, 4
	addiu	$5, $5, 4
	addiu	$6, $6, -1
	bnez	$6, ref_bb28_1
	nop
ref_bb28_2:
	jr	$ra
	nop
