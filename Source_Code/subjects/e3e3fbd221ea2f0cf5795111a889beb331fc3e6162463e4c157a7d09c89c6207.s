probe:
    # Preserve $s0 on stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Handle the zero case
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop

    # Count trailing zeros
    # Algorithm: isolate LSB (x & -x), then find log2
    # Or: use bit manipulation to count trailing zeros
    li      $v0, 0          # count = 0
    li      $s0, 1          # mask = 1

p_loop:
    and     $t0, $a0, $s0
    bne     $t0, $zero, p_done
    nop
    
    addi    $v0, $v0, 1
    sll     $s0, $s0, 1
    
    # Check if we've checked all 32 bits
    li      $t1, 32
    bne     $v0, $t1, p_loop
    nop

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop