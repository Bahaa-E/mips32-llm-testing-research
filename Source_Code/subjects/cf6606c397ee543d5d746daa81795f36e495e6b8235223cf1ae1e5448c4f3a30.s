probe:
    # Preserve $s0-$s7 on the stack
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    li      $v0, 0          # Initialize counter to 0
    li      $t0, 0          # Initialize index i = 0

p_loop:
    beq     $t0, $a2, p_done
    nop

    # Calculate offsets: index * 4
    sll     $t1, $t0, 2
    
    # Load words from arrays
    addu    $t2, $a0, $t1
    lw      $t3, 0($t2)
    addu    $t4, $a1, $t1
    lw      $t5, 0($t4)

    # Compare elements
    bne     $t3, $t5, p_next
    nop
    
    # Increment counter if equal
    addi    $v0, $v0, 1

p_next:
    addi    $t0, $t0, 1
    j       p_loop
    nop

p_done:
    # Restore $s0-$s7
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 32

    jr      $ra
    nop