probe:
	blez	$5, ref_bb26_5
	nop
	addiu	$3, $zero, 0
	addiu	$6, $zero, 0
	addiu	$2, $zero, 0
	j	ref_bb26_3
	nop
ref_bb26_2:
	slt	$t9, $2, $7
	movn	$2, $7, $t9
	addiu	$4, $4, 4
	addiu	$3, $3, 1
	move	$6, $7
	beq	$5, $3, ref_bb26_6
	nop
ref_bb26_3:
	addiu	$7, $zero, 1
	beqz	$3, ref_bb26_2
	nop
	lw	$t9, 0($4)
	lw	$7, -4($4)
	slt	$t9, $7, $t9
	addiu	$6, $6, 1
	addiu	$7, $zero, 1
	movn	$7, $6, $t9
	j	ref_bb26_2
	nop
ref_bb26_5:
	addiu	$2, $zero, 0
ref_bb26_6:
	jr	$ra
	nop
