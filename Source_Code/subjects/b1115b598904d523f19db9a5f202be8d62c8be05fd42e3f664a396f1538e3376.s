probe:
    # Preserve $s0-$s7, $fp, $gp (none used, but stack frame required for alignment)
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
    sw    $gp, 36($sp)

    li    $v0, 0            # Counter = 0
    ble   $a1, 1, p_exit   # If length <= 1, no pairs possible
    nop

    li    $t0, 0            # Index i = 0
    subu  $t1, $a1, 1       # Limit = length - 1

p_loop:
    sll   $t2, $t0, 2       # Offset = i * 4
    addu  $t2, $t2, $a0     # Address of arr[i]
    lw    $t3, 0($t2)       # val1 = arr[i]
    lw    $t4, 4($t2)       # val2 = arr[i+1]

    # Check if either is zero
    beqz  $t3, p_next
    nop
    beqz  $t4, p_next
    nop

    # Check signs: (val1 ^ val2) < 0 implies opposite signs
    xor   $t5, $t3, $t4
    bgez  $t5, p_next
    nop

    addiu $v0, $v0, 1       # Increment count

p_next:
    addiu $t0, $t0, 1
    blt   $t0, $t1, p_loop
    nop

p_exit:
    # Restore registers
    lw    $s0, 0($sp)
    lw    $s1, 4($sp)
    lw    $s2, 8($sp)
    lw    $s3, 12($sp)
    lw    $s4, 16($sp)
    lw    $s5, 20($sp)
    lw    $s6, 24($sp)
    lw    $s7, 28($sp)
    lw    $fp, 32($sp)
    lw    $gp, 36($sp)
    addiu $sp, $sp, 40
    jr    $ra
    nop