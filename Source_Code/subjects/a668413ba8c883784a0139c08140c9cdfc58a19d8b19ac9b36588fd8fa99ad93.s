probe:
    # If input is zero, return 32
    beq $a0, $zero, p_ret32
     nop

    # Initialize counter and isolate lowest set bit
    li  $t0, 1
    and $t1, $a0, $v0        # $t1 = $a0 & 1 (test LSB)
    bne $t1, $zero, p_ret1   # If bit 0 set, count = 0
     nop

    # Loop: shift right, increment counter, check next bit
    li  $t2, 31              # Max iterations remaining (bits 1..31)

p_loop:
    srl $a0, $a0, 1          # Shift right to examine next bit
    addi $t0, $t0, 1         # Increment count
    and  $t1, $a0, $v0       # Test new LSB
    bne  $t1, $zero, p_ret_t0
     nop
    addi $t2, $t2, -1        # Decrement remaining
    bne  $t2, $zero, p_loop  # Continue if bits remain
     nop

    # Should not reach here for non-zero input, but safety:
    j    p_ret_t0
     nop

p_ret1:
    move $v0, $zero          # Return 0
    jr   $ra
     nop

p_ret_t0:
    move $v0, $t0            # Return count in $t0
    jr   $ra
     nop

p_ret32:
    li   $v0, 32             # Return 32 for zero input
    jr   $ra
     nop