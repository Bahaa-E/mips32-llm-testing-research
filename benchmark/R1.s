probe:
	addiu	$2, $zero, 0
	addiu	$3, $zero, 32
ref_bb24_1:
	andi	$t9, $4, 1
	sll	$2, $2, 1
	or	$2, $2, $t9
	addiu	$3, $3, -1
	srl	$4, $4, 1
	bnez	$3, ref_bb24_1
	nop
	jr	$ra
	nop
