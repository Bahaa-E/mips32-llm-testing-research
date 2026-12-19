probe:
	addiu	$2, $zero, 0
	blez	$6, ref_bb22_3
	nop
ref_bb22_1:
	lw	$3, 0($5)
	lw	$7, 0($4)
	bne	$7, $3, ref_bb22_4
	nop
	addiu	$4, $4, 4
	addiu	$5, $5, 4
	addiu	$6, $6, -1
	bnez	$6, ref_bb22_1
	nop
ref_bb22_3:
	jr	$ra
	nop
ref_bb22_4:
	slt	$t9, $7, $3
	addiu	$2, $zero, 1
	addiu	$3, $zero, -1
	movn	$2, $3, $t9
	jr	$ra
	nop
