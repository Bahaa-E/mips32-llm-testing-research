probe:
	beqz	$4, ref_bb11_4
	nop
	sra	$t9, $4, 31
	xor	$2, $4, $t9
	subu	$6, $2, $t9
	addiu	$2, $zero, 0
	lui	$t9, 52428
	ori	$3, $t9, 52429
	lui	$t9, 20971
	ori	$4, $t9, 34079
	lui	$t9, 6553
	ori	$5, $t9, 39322
	addiu	$7, $zero, -8
ref_bb11_2:
	multu	$6, $3
	mfhi	$t9
	multu	$6, $4
	mfhi	$8
	srl	$9, $t9, 3
	multu	$9, $5
	mfhi	$10
	and	$t9, $t9, $7
	sll	$11, $9, 1
	addu	$t9, $t9, $11
	subu	$t9, $6, $t9
	sltiu	$11, $6, 100
	addu	$t9, $2, $t9
	sll	$2, $10, 1
	sll	$6, $10, 3
	addu	$2, $6, $2
	subu	$2, $2, $9
	addu	$2, $t9, $2
	srl	$6, $8, 5
	beqz	$11, ref_bb11_2
	nop
	jr	$ra
	nop
ref_bb11_4:
	addiu	$2, $zero, 0
	jr	$ra
	nop
