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

p_loop:
    bge     $s1, $a1, p_check_final
    nop

    sll     $t0, $s1, 2     # offset = i * 4
    addu    $t1, $a0, $t0   # addr = base + offset
    lw      $s3, 0($t1)     # curr_val = array[i]

    bne     $s3, $s2, p_reset
    nop

    # Values equal, increment run
    addi    $s0, $s0, 1
    j       p_next
    nop

p_reset:
    # Check if current run is the new max
    ble     $s0, $v0, p_update_run
    nop
    move    $v0, $s0
p_update_run:
    move    $s0, 1
    move    $s2, $s3

p_next:
    addi    $s1, $s1, 1
    j       p_loop
    nop

p_check_final:
    ble     $s0, $v0, p_exit
    nop
    move    $v0, $s0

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