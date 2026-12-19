probe:
    # Preserve necessary registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle the zero case
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop

    # Initialize count
    li      $v0, 0
    li      $s0, 1

p_loop:
    # Check if the least significant bit is set
    and     $t0, $a0, $s0
    bne     $t0, $zero, p_done
    nop

    # Increment count and shift input right
    addi    $v0, $v0, 1
    srl     $a0, $a0, 1
    
    # Continue loop
    j       p_loop
    nop

p_done:
    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop