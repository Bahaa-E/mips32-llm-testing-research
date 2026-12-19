probe:
    addu $v0, $zero, $zero
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t1, 0($a0)
    addiu $a1, $a1, -1
p_pair:
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    beq $t1, $zero, p_next
    nop
    beq $t2, $zero, p_next
    nop
    xor $t3, $t1, $t2
    srl $t3, $t3, 31
    addu $v0, $v0, $t3
p_next:
    addu $t1, $t2, $zero
    addiu $a1, $a1, -1
    bne $a1, $zero, p_pair
    nop
p_done:
    jr $ra
    nop