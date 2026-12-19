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
    li      $v0, 1          # max_run = 1
    li      $s0, 1          # current_run = 1
    lw      $s1, 0($a0)     # prev_val = array[0]
    li      $s2, 1          # i = 1

p_loop:
    bge     $s2, $a1, p_exit
    nop

    sll     $s3, $s2, 2     # offset = i * 4
    addu    $s3, $s3, $a0   # addr = base + offset
    lw      $s4, 0($s3)     # curr_val = array[i]

    bne     $s4, $s1, p_reset
    nop

    # Values equal
    addi    $s0, $s0, 1     # current_run++
    b       p_check_max
    nop

p_reset:
    move    $s1, $s4        # prev_val = curr_val
    li      $s0, 1          # current_run = 1

p_check_max:
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0        # max_run = current_run

p_next:
    addi    $s2, $s2, 1     # i++
    b       p_loop
    nop

p_exit:
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop