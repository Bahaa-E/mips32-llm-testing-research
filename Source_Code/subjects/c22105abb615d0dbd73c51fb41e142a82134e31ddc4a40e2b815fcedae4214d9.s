probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle the zero case
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop

    # Count trailing zeros
    # Strategy: isolate the lowest set bit (x & -x), 
    # then use a De Bruijn sequence or binary search.
    # Here we use a simple loop for clarity/compatibility.
    li      $v0, 0
    li      $s0, 1
p_loop:
    and     $t0, $a0, $s0
    bne     $t0, $zero, p_done
    nop
    
    addi    $v0, $v0, 1
    sll     $s0, $s0, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop