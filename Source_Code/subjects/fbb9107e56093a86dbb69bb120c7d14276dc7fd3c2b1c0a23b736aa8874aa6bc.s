probe:
    # Preserve $s0 on stack (only one $s register needed for sum)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    li      $v0, 0          # Initialize sum to 0
    li      $s0, 0          # Initialize index i = 0

p_loop:
    beq     $s0, $a1, p_exit
    nop

    # Calculate address: base + (i * 4)
    sll     $t0, $s0, 2     # $t0 = i * 4
    addu    $t0, $t0, $a0   # $t0 = &array[i]
    lw      $t1, 0($t0)     # $t1 = array[i]

    # Add to sum (modulo 2^32 is implicit in MIPS 32-bit add)
    addu    $v0, $v0, $t1

    # Increment index
    addiu   $s0, $s0, 1
    j       p_loop
    nop

p_exit:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop