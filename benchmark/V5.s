probe:
	blez	$5, ref_bb16_9
	nop
	addiu	$3, $zero, 0
	addiu	$2, $zero, 0
	j	ref_bb16_4
	nop
ref_bb16_2:
	move	$6, $3
ref_bb16_3:
	xor	$t9, $6, $3
	sltiu	$t9, $t9, 1
	addu	$2, $2, $t9
	addiu	$3, $3, 1
	beq	$3, $5, ref_bb16_10
	nop
ref_bb16_4:
	addiu	$6, $zero, 0
	beqz	$3, ref_bb16_3
	nop
	sll	$t9, $3, 2
	addu	$t9, $4, $t9
	lw	$7, 0($t9)
	addiu	$6, $zero, 0
	move	$8, $4
ref_bb16_6:
	lw	$t9, 0($8)
	beq	$t9, $7, ref_bb16_3
	nop
	addiu	$8, $8, 4
	addiu	$6, $6, 1
	bne	$3, $6, ref_bb16_6
	nop
	j	ref_bb16_2
	nop
ref_bb16_9:
	addiu	$2, $zero, 0
ref_bb16_10:
	jr	$ra
	nop
