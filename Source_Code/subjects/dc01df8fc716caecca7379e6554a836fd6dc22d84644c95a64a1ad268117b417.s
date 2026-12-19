probe:
    move $v0, $a0
    bgez $a0, p_second
    nop
    subu $v0, $zero, $a0
p_second:
    bgez $a1, p_gcd
    nop
    subu $a1, $zero, $a1
p_gcd:
    beq $a1, $zero, p_done
    nop
    divu $v0, $a1
    move $v0, $a1
    mfhi $a1
    j p_gcd
    nop
p_done:
    jr $ra
    nop