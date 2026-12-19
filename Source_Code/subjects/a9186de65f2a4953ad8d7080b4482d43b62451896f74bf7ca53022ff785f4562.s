probe:
    # Save registers to stack (8-byte aligned)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Default return value (equal)
    li      $t0, 0          # Loop index i = 0

p_loop:
    beq     $t0, $a2, p_done # If i == length, return 0
    nop

    # Load elements
    sll     $t1, $t0, 2     # i * 4
    addu    $t2, $a0, $t1   # base1 + offset
    lw      $t3, 0($t2)     # val1 = array1[i]
    addu    $t2, $a1, $t1   # base2 + offset
    lw      $t4, 0($t2)     # val2 = array2[i]

    # Compare
    blt     $t3, $t4, p_less
    nop
    bgt     $t3, $t4, p_greater
    nop

    # Continue loop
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
    addu    $sp, $sp, 8
    jr      $ra
    nop