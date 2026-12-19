probe:
	beqz	$4, ref_bb7_5
	nop
	andi	$t9, $4, 1
	addiu	$2, $zero, 0
	bnez	$t9, ref_bb7_4
	nop
	addiu	$2, $zero, 0
ref_bb7_3:
	srl	$t9, $4, 1
	addiu	$2, $2, 1
	andi	$3, $4, 2
	move	$4, $t9
	beqz	$3, ref_bb7_3
	nop
ref_bb7_4:
	jr	$ra
	nop
ref_bb7_5:
	addiu	$2, $zero, 32
	jr	$ra
	nop
