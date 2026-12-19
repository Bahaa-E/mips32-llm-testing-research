probe:
	addiu	$2, $zero, 0
	blez	$5, ref_bb29_3
	nop
	addiu	$3, $zero, -1000
ref_bb29_2:
	lw	$t9, 0($4)
	slt	$6, $3, $t9
	movn	$3, $t9, $6
	subu	$t9, $3, $t9
	slt	$6, $2, $t9
	movn	$2, $t9, $6
	addiu	$4, $4, 4
	addiu	$5, $5, -1
	bnez	$5, ref_bb29_2
	nop
ref_bb29_3:
	jr	$ra
	nop
