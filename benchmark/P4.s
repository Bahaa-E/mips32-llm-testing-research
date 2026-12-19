probe:
	addiu	$sp, $sp, -32
	sw	$ra, 28($sp)
	sw	$18, 24($sp)
	sw	$17, 20($sp)
	sw	$16, 16($sp)
	blez	$5, ref_bb21_4
	nop
	move	$17, $5
	move	$18, $4
	addiu	$16, $zero, 0
ref_bb21_2:
	lw	$4, 0($18)
	jal	positive
	nop
	addu	$16, $2, $16
	addiu	$18, $18, 4
	addiu	$17, $17, -1
	bnez	$17, ref_bb21_2
	nop
	j	ref_bb21_5
	nop
ref_bb21_4:
	addiu	$16, $zero, 0
ref_bb21_5:
	move	$2, $16
	lw	$16, 16($sp)
	lw	$17, 20($sp)
	lw	$18, 24($sp)
	lw	$ra, 28($sp)
	addiu	$sp, $sp, 32
	jr	$ra
	nop
