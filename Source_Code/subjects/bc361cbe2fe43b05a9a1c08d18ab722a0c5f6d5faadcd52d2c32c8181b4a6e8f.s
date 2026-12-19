probe:
    # Preserve registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Handle length 0 case
    li      $v0, 0
    blez    $a1, p_exit
    nop

    # Initialize: max_run = 1, current_run = 1
    li      $s0, 1          # $s0 = max_run
    li      $s1, 1          # $s1 = current_run
    li      $t0, 1          # $t0 = index i = 1

p_loop:
    bge     $t0, $a1, p_done
    nop

    # Load current and previous elements
    sll     $t1, $t0, 2     # offset = i * 4
    addu    $t2, $a0, $t1   # addr = base + offset
    lw      $t3, 0($t2)     # current = arr[i]
    lw      $t4, -4($t2)    # prev = arr[i-1]

    # Check if current > prev
    ble     $t3, $t4, p_reset
    nop

    # If strictly increasing, increment current_run
    addi    $s1, $s1, 1
    b       p_check_max
    nop

p_reset:
    li      $s1, 1

p_check_max:
    # If current_run > max_run, update max_run
    ble     $s1, $s0, p_next
    nop
    move    $s0, $s1

p_next:
    addi    $t0, $t0, 1
    b       p_loop
    nop

p_done:
    move    $v0, $s0

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop