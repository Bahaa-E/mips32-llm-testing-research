probe:
	slti	$t9, $5, 2
	addiu	$2, $zero, 0
	bnez	$t9, ref_bb27_9
	nop
	addiu	$3, $5, -1
	addiu	$2, $zero, 0
	j	ref_bb27_4
	nop
ref_bb27_2:
	lw	$t9, 0($4)
	srl	$5, $t9, 31
ref_bb27_3:
	addu	$2, $2, $5
	addiu	$4, $4, 4
	addiu	$3, $3, -1
	beqz	$3, ref_bb27_9
	nop
ref_bb27_4:
	lw	$6, 4($4)
	bltz	$6, ref_bb27_7
	nop
ref_bb27_5:
	bgtz	$6, ref_bb27_2
	nop
	addiu	$5, $zero, 0
	j	ref_bb27_3
	nop
ref_bb27_7:
	lw	$t9, 0($4)
	addiu	$5, $zero, 1
	bgtz	$t9, ref_bb27_3
	nop
	j	ref_bb27_5
	nop
ref_bb27_9:
	jr	$ra
	nop
