probe:
	slti	$2, $5, 2
	bnez	$2, ref_bb13_6
	nop
	lw	$t9, 0($4)
	lw	$3, 4($4)
	slt	$t9, $3, $t9
	bnez	$t9, ref_bb13_6
	nop
	addiu	$2, $4, 8
	addiu	$4, $zero, 2
ref_bb13_3:
	move	$3, $4
	beq	$5, $4, ref_bb13_5
	nop
	lw	$t9, -4($2)
	lw	$4, 0($2)
	slt	$t9, $4, $t9
	addiu	$4, $3, 1
	addiu	$2, $2, 4
	beqz	$t9, ref_bb13_3
	nop
ref_bb13_5:
	slt	$t9, $3, $5
	xori	$2, $t9, 1
ref_bb13_6:
	jr	$ra
	nop
