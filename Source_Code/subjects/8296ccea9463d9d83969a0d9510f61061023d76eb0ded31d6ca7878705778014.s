probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Initialize: max_so_far = 0, current_max = 0
    li      $v0, 0
    li      $s0, 0
    li      $s1, 0          # loop index i

p_loop:
    beq     $s1, $a1, p_done
    nop

    # Load array[i]
    sll     $t0, $s1, 2
    addu    $t0, $t0, $a0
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
    addiu   $s1, $s1, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop