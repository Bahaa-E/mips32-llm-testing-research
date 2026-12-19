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

    # Initialize counter and loop index
    li      $v0, 0          # $v0 = count
    li      $t0, 0          # $t0 = index i

p_loop:
    beq     $t0, $a2, p_done
    nop

    # Calculate offsets and load words
    sll     $t1, $t0, 2     # $t1 = i * 4
    addu    $t2, $a0, $t1   # $t2 = base1 + offset
    lw      $t3, 0($t2)     # $t3 = array1[i]
    addu    $t4, $a1, $t1   # $t4 = base2 + offset
    lw      $t5, 0($t4)     # $t5 = array2[i]

    # Compare elements
    bne     $t3, $t5, p_next
    nop
    addi    $v0, $v0, 1     # Increment count if equal

p_next:
    addi    $t0, $t0, 1     # i++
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