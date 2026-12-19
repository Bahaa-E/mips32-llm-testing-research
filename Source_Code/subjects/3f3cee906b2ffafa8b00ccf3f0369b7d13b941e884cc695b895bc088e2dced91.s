probe:
    # Preserve callee-saved registers
    subu    $sp, $sp, 36
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)

    # Initialize count ($v0) and loop index ($s0)
    li      $v0, 0
    li      $s0, 0

p_outer_loop:
    beq     $s0, $a1, p_done
    nop

    # Load current element
    sll     $t0, $s0, 2
    addu    $t0, $t0, $a0
    lw      $t1, 0($t0)

    # Check if this element was already counted
    # Iterate from 0 to s0-1
    li      $s1, 0
p_inner_loop:
    beq     $s1, $s0, p_is_unique
    nop
    sll     $t2, $s1, 2
    addu    $t2, $t2, $a0
    lw      $t3, 0($t2)
    beq     $t1, $t3, p_next_outer
    nop
    addi    $s1, $s1, 1
    j       p_inner_loop
    nop

p_is_unique:
    addi    $v0, $v0, 1

p_next_outer:
    addi    $s0, $s0, 1
    j       p_outer_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop