probe:
    # Preserve registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Initialize variables
    li      $v0, 0          # max_run = 0
    blez    $a1, p_done     # if length <= 0, return 0
    li      $v0, 1          # max_run = 1
    li      $s0, 1          # current_run = 1
    li      $t0, 1          # i = 1

p_loop:
    bge     $t0, $a1, p_done # if i >= length, done
    nop

    # Load current and previous elements
    sll     $t1, $t0, 2     # offset = i * 4
    addu    $t1, $t1, $a0   # addr = base + offset
    lw      $t2, 0($t1)     # current = array[i]
    lw      $t3, -4($t1)    # prev = array[i-1]

    # Check if strictly increasing
    ble     $t2, $t3, p_reset
    nop

    # Increment current_run
    addi    $s0, $s0, 1
    b       p_check_max
    nop

p_reset:
    li      $s0, 1

p_check_max:
    # Update max_run if current_run > max_run
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0

p_next:
    addi    $t0, $t0, 1
    b       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop