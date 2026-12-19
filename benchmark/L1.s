probe:
	addiu	$2, $zero, 0
	beqz	$4, ref_bb6_2
	nop
ref_bb6_1:
	andi	$t9, $4, 1
	addu	$2, $2, $t9
	srl	$t9, $4, 1
	sltiu	$3, $4, 2
	move	$4, $t9
	beqz	$3, ref_bb6_1
	nop
ref_bb6_2:
	jr	$ra
	nop
