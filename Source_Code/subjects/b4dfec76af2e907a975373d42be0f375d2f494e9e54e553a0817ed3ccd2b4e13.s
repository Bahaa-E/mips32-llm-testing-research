probe:
    addu $v0, $zero, $zero
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t0, 0($a0)
    addiu $a1, $a1, -1
p_pair:
    lw $t1, 4($a0)
    addiu $a0, $a0, 4
    beq $t0, $zero, p_next
    nop
    beq $t1, $zero, p_next
    nop
    xor $t2, $t0, $t1
    srl $t2, $t2, 31
    addu $v0, $v0, $t2
p_next:
    addu $t0, $t1, $zero
    addiu $a1, $a1, -1
    bne $a1, $zero, p_pair
    nop
p_done:
    jr $ra
    nop