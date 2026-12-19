probe:
    # Preserve $s0-$s7 (though not strictly needed for this logic, per requirements)
    subu    $sp, $sp, 36
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)

    # Kadane's Algorithm:
    # max_so_far = 0 (empty allowed)
    # current_max = 0
    li      $v0, 0          # max_so_far
    li      $s0, 0          # current_max
    li      $s1, 0          # loop index i
    move    $s2, $a0        # base address
    move    $s3, $a1        # length

p_loop:
    bge     $s1, $s3, p_done
    nop

    # Load array[i]
    sll     $t0, $s1, 2
    addu    $t0, $t0, $s2
    lw      $t1, 0($t0)

    # current_max = max(0, current_max + array[i])
    addu    $s0, $s0, $t1
    bgez    $s0, p_check_max
    nop
    li      $s0, 0

p_check_max:
    # if current_max > max_so_far, max_so_far = current_max
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0

p_next:
    addi    $s1, $s1, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop