probe:
    # Save registers to stack
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    li      $v0, 0          # max_run = 0
    blez    $a1, p_exit     # if length <= 0, return 0
    
    li      $s0, 1          # current_run = 1
    li      $s1, 1          # i = 1
    lw      $s2, 0($a0)     # prev_val = array[0]
    move    $v0, $s0        # max_run = 1 (since length > 0)

p_loop:
    bge     $s1, $a1, p_exit
    nop

    sll     $t0, $s1, 2     # offset = i * 4
    addu    $t0, $t0, $a0
    lw      $s3, 0($t0)     # curr_val = array[i]

    bne     $s3, $s2, p_reset
    nop

    # Values equal, increment current_run
    addi    $s0, $s0, 1
    b       p_check_max
    nop

p_reset:
    move    $s0, 1          # current_run = 1
    move    $s2, $s3        # prev_val = curr_val

p_check_max:
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0        # max_run = current_run

p_next:
    addi    $s1, $s1, 1
    b       p_loop
    nop

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop