probe:
    addiu $sp, $sp, -24
    sw    $ra, 20($sp)
    sw    $s0, 16($sp)
    sw    $a0, 12($sp)

    # Handle zero case
    bnez  $a0, p_check_neg
    nop
    li    $v0, 1
    j     p_restore
    nop

p_check_neg:
    bgez  $a0, p_positive
    nop

    # Negative: compute abs(x) = ~x + 1
    not   $t0, $a0
    addiu $t0, $t0, 1
    j     p_count
    nop

p_positive:
    move  $t0, $a0

p_count:
    li    $s0, 0

p_loop:
    addiu $t0, $t0, -1
    srli  $t1, $t0, 28
    beq   $t1, $zero, p_loop
    addiu $s0, $s0, 1

    addiu $v0, $s0, 1

p_restore:
    lw    $s0, 16($sp)
    lw    $ra, 20($sp)
    addiu $sp, $sp, 24
    jr    $ra
    nop