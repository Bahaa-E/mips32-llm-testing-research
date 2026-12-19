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

    # Kadane's Algorithm
    # $v0: max_so_far (initialized to 0 for empty subarray)
    # $s0: current_max
    # $s1: loop index
    # $s2: array length
    # $s3: base address
    
    li      $v0, 0          # max_so_far = 0
    li      $s0, 0          # current_max = 0
    move    $s1, $zero      # i = 0
    move    $s2, $a1        # length
    move    $s3, $a0        # base

p_loop:
    bge     $s1, $s2, p_done
    nop

    # Load array[i]
    sll     $t0, $s1, 2
    addu    $t0, $t0, $s3
    lw      $t1, 0($t0)

    # current_max = max(array[i], current_max + array[i])
    addu    $t2, $s0, $t1
    move    $s0, $t2
    bge     $s0, $t1, p_skip_reset
    nop
    move    $s0, $t1

p_skip_reset:
    # max_so_far = max(max_so_far, current_max)
    bge     $v0, $s0, p_next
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