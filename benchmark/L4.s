probe:
	sra	$t9, $4, 31
	xor	$2, $4, $t9
	subu	$3, $2, $t9
	beqz	$5, ref_bb9_4
	nop
	sra	$t9, $5, 31
	xor	$2, $5, $t9
	subu	$4, $2, $t9
ref_bb9_2:
	move	$2, $4
	divu	$3, $4
	teq	$4, $zero
	mfhi	$4
	move	$3, $2
	bnez	$4, ref_bb9_2
	nop
	jr	$ra
	nop
ref_bb9_4:
	move	$2, $3
	jr	$ra
	nop
