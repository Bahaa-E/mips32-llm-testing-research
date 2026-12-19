probe:
    # Preserve $s0-$s7 (8 registers * 4 bytes = 32 bytes)
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    li      $v0, 0          # Default return value (equal)
    li      $t0, 0          # Loop index i = 0

p_loop:
    beq     $t0, $a2, p_done
    nop

    # Calculate offsets and load words
    sll     $t1, $t0, 2     # i * 4
    addu    $t2, $a0, $t1   # base1 + offset
    addu    $t3, $a1, $t1   # base2 + offset
    lw      $t4, 0($t2)
    lw      $t5, 0($t3)

    # Compare signed words
    beq     $t4, $t5, p_next
    nop

    # If t4 < t5, return -1, else 1
    slt     $t6, $t4, $t5
    beq     $t6, $zero, p_greater
    nop
    li      $v0, -1
    j       p_done
    nop

p_greater:
    li      $v0, 1
    j       p_done
    nop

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