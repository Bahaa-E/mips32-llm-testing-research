probe:
    # Preserve $s registers used for local state
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    li      $v0, 0          # Initialize max_diff to 0
    blez    $a1, p_exit     # If length <= 0, return 0
    li      $s0, 1          # i = 1
    
p_outer:
    bge     $s0, $a1, p_exit # If i >= length, done
    nop
    
    li      $s1, 0          # j = 0
p_inner:
    bge     $s1, $s0, p_next_i # If j >= i, move to next i
    nop
    
    # Load a[i] and a[j]
    sll     $t0, $s0, 2
    addu    $t0, $t0, $a0
    lw      $s2, 0($t0)     # s2 = a[i]
    
    sll     $t1, $s1, 2
    addu    $t1, $t1, $a0
    lw      $s3, 0($t1)     # s3 = a[j]
    
    # Calculate diff = a[i] - a[j]
    sub     $s4, $s2, $s3
    
    # If diff > v0, update v0
    ble     $s4, $v0, p_next_j
    nop
    move    $v0, $s4
    
p_next_j:
    addi    $s1, $s1, 1
    j       p_inner
    nop
    
p_next_i:
    addi    $s0, $s0, 1
    j       p_outer
    nop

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