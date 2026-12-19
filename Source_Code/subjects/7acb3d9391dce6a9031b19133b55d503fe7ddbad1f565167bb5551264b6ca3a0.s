probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Handle the zero case: if $a0 == 0, return 32
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop
    
    # Count trailing zeros using a bit manipulation trick:
    # (x & -x) isolates the lowest set bit.
    # We then find the log2 of that isolated bit.
    neg     $s0, $a0
    and     $a0, $a0, $s0
    
    # Binary search for the bit position (De Bruijn sequence approach)
    # Map the isolated bit to a position 0-31
    # Constant: 0x077CB531
    lui     $t0, 0x077C
    ori     $t0, $t0, 0xB531
    multu   $a0, $t0
    mfhi    $v0
    
    # The result is in the high 32 bits of the product
    # We need a lookup table for the mapping, but since we cannot use 
    # static data, we use a small shift/logic sequence or a stack-based table.
    # For simplicity and compatibility, we use a small stack-based jump table.
    
    # Map the high 5 bits of the product to the index
    srl     $v0, $v0, 27
    
    # Table of trailing zero counts for the De Bruijn sequence
    # Indices: 0, 1, 28, 2, 29, 14, 24, 3, 30, 22, 20, 15, 25, 17, 4, 8, 
    #          31, 27, 13, 23, 21, 19, 16, 7, 26, 12, 18, 6, 11, 5, 10, 9
    subu    $sp, $sp, 32
    li      $t0, 0x090A050B
    sw      $t0, 28($sp)
    li      $t0, 0x06120C1A
    sw      $t0, 24($sp)
    li      $t0, 0x07101315
    sw      $t0, 20($sp)
    li      $t0, 0x140F1603
    sw      $t0, 16($sp)
    li      $t0, 0x180E1D02
    sw      $t0, 12($sp)
    li      $t0, 0x1C011B00
    sw      $t0, 8($sp)
    
    addu    $t1, $sp, $v0
    lb      $v0, 0($t1)
    addu    $sp, $sp, 32

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop