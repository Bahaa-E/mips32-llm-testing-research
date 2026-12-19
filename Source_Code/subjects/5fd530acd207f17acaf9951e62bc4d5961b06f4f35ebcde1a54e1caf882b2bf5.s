probe:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    jal   p_probe_impl
    nop
    lw    $ra, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra
    nop

p_probe_impl:
    # Detect overflow: signs of both operands equal, but sign of result differs
    li    $t0, 0x80000000
    and   $t1, $a0, $t0          # sign bit of a0
    and   $t2, $a1, $t0          # sign bit of a1
    bne   $t1, $t2, p_probe_ok   # different signs: no overflow possible
    nop
    add   $t3, $a0, $a1          # perform addition
    and   $t4, $t3, $t0          # sign bit of result
    beq   $t1, $t4, p_probe_ret  # same sign: no overflow
    nop

    # Overflow occurred: saturate
    bne   $t1, $zero, p_probe_neg
    nop
    li    $v0, 0x7FFFFFFF        # positive overflow
    jr    $ra
    nop
p_probe_neg:
    li    $v0, 0x80000000        # negative overflow
    jr    $ra
    nop

p_probe_ok:
    add   $v0, $a0, $a1
    jr    $ra
    nop