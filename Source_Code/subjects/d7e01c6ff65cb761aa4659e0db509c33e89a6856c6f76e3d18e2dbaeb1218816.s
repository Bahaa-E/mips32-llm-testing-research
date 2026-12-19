probe:
    # Preserve $s0-$s7 on the stack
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

    li      $v0, 0          # Default return value (equal)
    li      $t0, 0          # Index i = 0

p_loop:
    beq     $t0, $a2, p_done
    nop

    # Calculate offsets and load words
    sll     $t1, $t0, 2     # i * 4
    addu    $t2, $a0, $t1   # base1 + offset
    addu    $t3, $a1, $t1   # base2 + offset
    lw      $s0, 0($t2)
    lw      $s1, 0($t3)

    # Compare elements
    blt     $s0, $s1, p_less
    nop
    bgt     $s0, $s1, p_greater
    nop

    # Continue if equal
    addi    $t0, $t0, 1
    j       p_loop
    nop

p_less:
    li      $v0, -1
    j       p_done
    nop

p_greater:
    li      $v0, 1
    j       p_done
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