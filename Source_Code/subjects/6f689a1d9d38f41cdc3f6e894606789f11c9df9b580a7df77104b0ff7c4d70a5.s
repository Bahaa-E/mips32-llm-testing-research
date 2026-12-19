probe:
    # Preserve $s registers used for local state
    subu    $sp, $sp, 16
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)

    # Initialize: max_so_far ($s0) = 0, current_max ($s1) = 0
    li      $s0, 0
    li      $s1, 0
    li      $s2, 0          # loop index i
    move    $s3, $a1        # length

p_loop:
    bge     $s2, $s3, p_done
    nop

    # Load array[i]
    sll     $t0, $s2, 2
    addu    $t0, $t0, $a0
    lw      $t1, 0($t0)

    # current_max = max(0, current_max + array[i])
    addu    $s1, $s1, $t1
    bgez    $s1, p_check_max
    nop
    li      $s1, 0

p_check_max:
    # max_so_far = max(max_so_far, current_max)
    ble     $s1, $s0, p_next
    nop
    move    $s0, $s1

p_next:
    addi    $s2, $s2, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s0

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
    nop