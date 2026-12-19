probe:
	slti	$t9, $5, 2
	addiu	$2, $zero, 0
	bnez	$t9, ref_bb14_3
	nop
	addiu	$3, $4, 4
	addiu	$4, $5, -1
	addiu	$2, $zero, 0
ref_bb14_2:
	lw	$t9, 0($3)
	lw	$5, -4($3)
	slt	$t9, $5, $t9
	addu	$2, $2, $t9
	addiu	$3, $3, 4
	addiu	$4, $4, -1
	bnez	$4, ref_bb14_2
	nop
ref_bb14_3:
	jr	$ra
	nop
