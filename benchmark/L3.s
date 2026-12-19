probe:
	sra	$t9, $4, 31
	xor	$2, $4, $t9
	subu	$3, $2, $t9
	sltiu	$t9, $3, 10
	addiu	$2, $zero, 1
	bnez	$t9, ref_bb8_3
	nop
	addiu	$2, $zero, 1
	lui	$t9, 52428
	ori	$4, $t9, 52429
ref_bb8_2:
	multu	$3, $4
	mfhi	$t9
	srl	$t9, $t9, 3
	addiu	$2, $2, 1
	sltiu	$5, $3, 100
	move	$3, $t9
	beqz	$5, ref_bb8_2
	nop
ref_bb8_3:
	jr	$ra
	nop
