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

    # Load elements: array1[i] in $t1, array2[i] in $t2
    sll     $t3, $t0, 2     # $t3 = i * 4
    addu    $t4, $a0, $t3
    lw      $t1, 0($t4)
    addu    $t5, $a1, $t3
    lw      $t2, 0($t5)

    # Compare elements
    blt     $t1, $t2, p_less
    nop
    bgt     $t1, $t2, p_greater
    nop

    # If equal, continue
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