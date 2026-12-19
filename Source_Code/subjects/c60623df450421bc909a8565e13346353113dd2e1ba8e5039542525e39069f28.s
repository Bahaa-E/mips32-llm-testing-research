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

    # Load words from arrays
    sll     $t1, $t0, 2     # Offset = i * 4
    addu    $t2, $a0, $t1   # Address array1[i]
    lw      $t3, 0($t2)
    addu    $t2, $a1, $t1   # Address array2[i]
    lw      $t4, 0($t2)

    # Compare signed values
    beq     $t3, $t4, p_next
    nop

    # If t3 < t4, return -1; else return 1
    slt     $t5, $t3, $t4
    beq     $t5, $zero, p_greater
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