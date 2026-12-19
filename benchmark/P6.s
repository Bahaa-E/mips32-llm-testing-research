probe:
	addiu	$sp, $sp, -40
	sw	$ra, 36($sp)
	sw	$19, 32($sp)
	sw	$18, 28($sp)
	sw	$17, 24($sp)
	sw	$16, 20($sp)
	blez	$5, ref_bb23_4
	nop
	move	$16, $5
	move	$17, $4
	addiu	$19, $zero, 0
	addiu	$18, $zero, 0
ref_bb23_2:
	lw	$4, 0($17)
	addiu	$19, $19, 1
	move	$5, $19
	jal	lowmul
	nop
	addu	$18, $2, $18
	addiu	$17, $17, 4
	bne	$16, $19, ref_bb23_2
	nop
	j	ref_bb23_5
	nop
ref_bb23_4:
	addiu	$18, $zero, 0
ref_bb23_5:
	move	$2, $18
	lw	$16, 20($sp)
	lw	$17, 24($sp)
	lw	$18, 28($sp)
	lw	$19, 32($sp)
	lw	$ra, 36($sp)
	addiu	$sp, $sp, 40
	jr	$ra
	nop
