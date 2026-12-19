probe:
    # Preserve registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Handle length 0 case
    li      $v0, 0
    blez    $a1, p_exit
    nop

    # Initialize: max_run ($v0) = 1, current_run ($s0) = 1
    li      $v0, 1
    li      $s0, 1
    
    # Loop setup: i = 1 to length-1
    li      $t0, 1          # i = 1
p_loop:
    bge     $t0, $a1, p_exit
    nop

    # Load current and previous elements
    sll     $t1, $t0, 2     # i * 4
    addu    $t1, $t1, $a0
    lw      $t2, 0($t1)     # array[i]
    lw      $t3, -4($t1)    # array[i-1]

    # Check if array[i] > array[i-1]
    ble     $t2, $t3, p_reset
    nop

    # Increment current_run
    addi    $s0, $s0, 1
    # Update max_run if current_run > max_run
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0
    j       p_next
    nop

p_reset:
    li      $s0, 1

p_next:
    addi    $t0, $t0, 1
    j       p_loop
    nop

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop