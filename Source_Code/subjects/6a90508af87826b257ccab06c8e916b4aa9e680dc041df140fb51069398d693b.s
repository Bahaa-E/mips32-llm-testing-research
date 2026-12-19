probe:
    # Preserve $s registers used for local state
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    li      $v0, 0          # Initialize max_diff = 0
    ble     $a1, 1, p_done  # If length < 2, return 0
    
    li      $s0, 0          # i = 0
p_outer:
    addi    $s1, $s0, 1     # j = i + 1
p_inner:
    # Load a[i] and a[j]
    sll     $t0, $s0, 2
    addu    $t0, $t0, $a0
    lw      $t1, 0($t0)     # $t1 = a[i]
    
    sll     $t2, $s1, 2
    addu    $t2, $t2, $a0
    lw      $t3, 0($t2)     # $t3 = a[j]
    
    sub     $t4, $t1, $t3   # diff = a[i] - a[j]
    
    # If diff > max_diff, update max_diff
    ble     $t4, $v0, p_next_j
    nop
    move    $v0, $t4
    
p_next_j:
    addi    $s1, $s1, 1
    blt     $s1, $a1, p_inner
    nop
    
    addi    $s0, $s0, 1
    addi    $t5, $a1, -1
    blt     $s0, $t5, p_outer
    nop

p_done:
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