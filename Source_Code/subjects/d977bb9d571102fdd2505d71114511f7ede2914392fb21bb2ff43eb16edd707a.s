probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Handle the zero case: if $a0 == 0, return 32
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop
    
    # Count trailing zeros using a bit manipulation trick
    # x & -x isolates the lowest set bit
    neg     $s0, $a0
    and     $s0, $a0, $s0
    
    # Now $s0 has only the lowest set bit. 
    # Use a De Bruijn sequence or simple binary search to find the index.
    # Here we use a binary search approach for clarity and compatibility.
    li      $v0, 0
    
    # Check if lower 16 bits are zero
    andi    $t0, $s0, 0xFFFF
    bne     $t0, $zero, p_check_8
    nop
    addi    $v0, $v0, 16
    srl     $s0, $s0, 16
    
p_check_8:
    andi    $t0, $s0, 0xFF
    bne     $t0, $zero, p_check_4
    nop
    addi    $v0, $v0, 8
    srl     $s0, $s0, 8
    
p_check_4:
    andi    $t0, $s0, 0xF
    bne     $t0, $zero, p_check_2
    nop
    addi    $v0, $v0, 4
    srl     $s0, $s0, 4
    
p_check_2:
    andi    $t0, $s0, 0x3
    bne     $t0, $zero, p_check_1
    nop
    addi    $v0, $v0, 2
    srl     $s0, $s0, 2
    
p_check_1:
    andi    $t0, $s0, 0x1
    bne     $t0, $zero, p_done
    nop
    addi    $v0, $v0, 1
    
p_done:
    # Restore $s0 and return
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop