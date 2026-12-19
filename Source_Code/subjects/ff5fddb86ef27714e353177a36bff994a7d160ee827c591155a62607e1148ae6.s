probe:
    # Preserve $s registers used for loop indices and tracking
    subu    $sp, $sp, 20
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $ra, 16($sp)

    li      $v0, 0          # Initialize max_diff = 0
    li      $s0, 0          # i = 0
    
p_outer:
    sub     $t0, $a1, 1     # length - 1
    bge     $s0, $t0, p_done
    nop

    addi    $s1, $s0, 1     # j = i + 1
p_inner:
    bge     $s1, $a1, p_next_i
    nop

    # Load a[i] and a[j]
    sll     $t1, $s0, 2
    addu    $t1, $t1, $a0
    lw      $s2, 0($t1)     # s2 = a[i]

    sll     $t2, $s1, 2
    addu    $t2, $t2, $a0
    lw      $s3, 0($t2)     # s3 = a[j]

    # Calculate diff = a[i] - a[j]
    sub     $t3, $s2, $s3

    # If diff > max_diff, update max_diff
    ble     $t3, $v0, p_skip_update
    nop
    move    $v0, $t3

p_skip_update:
    addi    $s1, $s1, 1
    j       p_inner
    nop

p_next_i:
    addi    $s0, $s0, 1
    j       p_outer
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $ra, 16($sp)
    addu    $sp, $sp, 20
    jr      $ra
    nop