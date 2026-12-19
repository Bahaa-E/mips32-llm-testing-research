probe:
    # Preserve $s0-$s7, $fp, $gp if used. Here we use $s0, $s1, $s2.
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $ra, 12($sp)

    # Initialize return value to 1 (assume nondecreasing)
    li      $v0, 1

    # Check length: if length <= 1, return 1
    li      $t0, 1
    ble     $a1, $t0, p_done
    nop

    # Setup loop: $s0 = base, $s1 = current index, $s2 = length - 1
    move    $s0, $a0
    li      $s1, 0
    addi    $s2, $a1, -1

p_loop:
    # Load A[i] and A[i+1]
    sll     $t0, $s1, 2
    addu    $t1, $s0, $t0
    lw      $t2, 0($t1)
    lw      $t3, 4($t1)

    # If A[i] > A[i+1], it is not nondecreasing
    ble     $t2, $t3, p_continue
    nop
    li      $v0, 0
    j       p_done
    nop

p_continue:
    addi    $s1, $s1, 1
    blt     $s1, $s2, p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $ra, 12($sp)
    addu    $sp, $sp, 32
    jr      $ra
    nop