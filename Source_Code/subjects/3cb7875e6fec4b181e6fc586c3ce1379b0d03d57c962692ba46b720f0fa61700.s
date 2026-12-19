probe:
    # Save registers to stack (8-byte aligned)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    li      $v0, 0          # Initialize sum to 0
    li      $s0, 0          # Initialize index i = 0

p_loop:
    beq     $s0, $a1, p_exit
    nop

    # Calculate address: base + (i * 4)
    sll     $t0, $s0, 2     # t0 = i * 4
    addu    $t0, $t0, $a0   # t0 = base + offset
    lw      $t1, 0($t0)    # Load array element
    nop

    # Add to sum (modulo 2^32 is implicit in MIPS add)
    addu    $v0, $v0, $t1

    # Increment index
    addiu   $s0, $s0, 1
    j       p_loop
    nop

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop