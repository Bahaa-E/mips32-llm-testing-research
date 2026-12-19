probe:
    # Preserve $s0-$s7, $fp, $gp
    # Stack frame size: 9 * 4 = 36 bytes. Align to 8 bytes: 40 bytes.
    addiu $sp, $sp, -40
    sw    $s0, 0($sp)
    sw    $s1, 4($sp)
    sw    $s2, 8($sp)
    sw    $s3, 12($sp)
    sw    $s4, 16($sp)
    sw    $s5, 20($sp)
    sw    $s6, 24($sp)
    sw    $s7, 28($sp)
    sw    $fp, 32($sp)
    # $gp is typically not saved in leaf/standard procedures, 
    # but per requirements:
    sw    $gp, 36($sp)

    # Arguments: $a0 = x, $a1 = lo, $a2 = hi
    move  $t0, $a0
    move  $t1, $a1
    move  $t2, $a2

    # Check if x < lo
    slt   $t3, $t0, $t1
    beq   $t3, $zero, p_check_hi
    nop

    # x < lo, return lo
    move  $v0, $t1
    j     p_exit
    nop

p_check_hi:
    # Check if x > hi
    slt   $t3, $t2, $t0
    beq   $t3, $zero, p_in_range
    nop

    # x > hi, return hi
    move  $v0, $t2
    j     p_exit
    nop

p_in_range:
    # lo <= x <= hi, return x
    move  $v0, $t0

p_exit:
    # Restore registers
    lw    $gp, 36($sp)
    lw    $fp, 32($sp)
    lw    $s7, 28($sp)
    lw    $s6, 24($sp)
    lw    $s5, 20($sp)
    lw    $s4, 16($sp)
    lw    $s3, 12($sp)
    lw    $s2, 8($sp)
    lw    $s1, 4($sp)
    lw    $s0, 0($sp)
    addiu $sp, $sp, 40

    jr    $ra
    nop