probe:
    # Save registers to stack (8-byte aligned)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Initialize counter to 0
    li      $t0, 0          # Initialize index i = 0

p_loop:
    beq     $t0, $a2, p_done
    nop

    # Calculate offsets: base + (i * 4)
    sll     $t1, $t0, 2     # t1 = i * 4
    addu    $t2, $a0, $t1   # t2 = addr of array1[i]
    addu    $t3, $a1, $t1   # t3 = addr of array2[i]

    # Load words
    lw      $s0, 0($t2)
    lw      $s1, 0($t3)

    # Compare
    bne     $s0, $s1, p_next
    nop

    # Increment counter if equal
    addi    $v0, $v0, 1

p_next:
    addi    $t0, $t0, 1     # i++
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8

    jr      $ra
    nop