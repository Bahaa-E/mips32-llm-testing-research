probe:
	blez	$5, ref_bb17_4
	nop
	addiu	$3, $zero, 0
	addiu	$2, $zero, 0
ref_bb17_2:
	lw	$t9, 0($4)
	addu	$3, $t9, $3
	slti	$t9, $3, 1
	movn	$3, $zero, $t9
	slt	$t9, $2, $3
	movn	$2, $3, $t9
	addiu	$4, $4, 4
	addiu	$5, $5, -1
	bnez	$5, ref_bb17_2
	nop
	jr	$ra
	nop
ref_bb17_4:
	addiu	$2, $zero, 0
	jr	$ra
	nop
