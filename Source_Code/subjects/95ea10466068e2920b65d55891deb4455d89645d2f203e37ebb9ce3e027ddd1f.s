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

    # Initialize count ($v0) and loop index ($t0)
    li      $v0, 0
    li      $t0, 0

p_loop:
    beq     $t0, $a1, p_done
    nop

    # Load current element
    sll     $t1, $t0, 2
    addu    $t1, $t1, $a0
    lw      $t2, 0($t1)

    # Check if already seen (inner loop)
    li      $t3, 0
    li      $t4, 0          # found flag
p_inner:
    beq     $t3, $t0, p_check_found
    nop
    sll     $t5, $t3, 2
    addu    $t5, $t5, $a0
    lw      $t6, 0($t5)
    beq     $t2, $t6, p_found
    nop
    addi    $t3, $t3, 1
    j       p_inner
    nop

p_found:
    li      $t4, 1

p_check_found:
    bnez    $t4, p_next
    nop
    addi    $v0, $v0, 1

p_next:
    addi    $t0, $t0, 1
    j       p_loop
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