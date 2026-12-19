probe:
	sltiu	$t9, $4, 2
	addiu	$2, $zero, 0
	bnez	$t9, ref_bb10_3
	nop
	addiu	$3, $zero, 1
	addiu	$2, $zero, 0
ref_bb10_2:
	sll	$3, $3, 1
	sltu	$t9, $3, $4
	addiu	$2, $2, 1
	bnez	$t9, ref_bb10_2
	nop
ref_bb10_3:
	jr	$ra
	nop
