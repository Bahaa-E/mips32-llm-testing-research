probe:
    # Preserve $s registers used for logic
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    # Kadane's Algorithm:
    # max_so_far = 0 (empty subarray allowed)
    # current_max = 0
    li      $s0, 0          # max_so_far
    li      $s1, 0          # current_max
    li      $s2, 0          # loop index i
    move    $s3, $a0         # base address
    move    $s4, $a1         # length

p_loop:
    bge     $s2, $s4, p_done
    nop

    # Load array[i]
    sll     $t0, $s2, 2
    addu    $t0, $t0, $s3
    lw      $t1, 0($t0)
    nop

    # current_max = max(0, current_max + array[i])
    addu    $s1, $s1, $t1
    bgez    $s1, p_check_max
    nop
    li      $s1, 0

p_check_max:
    # if current_max > max_so_far, max_so_far = current_max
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
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop