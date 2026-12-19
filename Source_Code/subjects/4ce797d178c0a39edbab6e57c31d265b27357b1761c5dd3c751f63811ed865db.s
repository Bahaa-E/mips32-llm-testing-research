probe:
    # If input is zero, return 32
    beq $a0, $zero, p_ret32
     nop

    # Initialize counter
    li  $t0, 0

    # Shift right one bit at a time, counting trailing zeros
    li  $t1, 1
    move $t2, $a0

p_loop:
    # Test if bit 0 of $t2 is set
    and $t3, $t2, $t1
    bne $t3, $zero, p_done
     nop

    # Increment counter and shift right
    addi $t0, $t0, 1
    srli $t2, $t2, 1
    j p_loop
     nop

p_done:
    move $v0, $t0
    jr   $ra
     nop

p_ret32:
    li  $v0, 32
    jr  $ra
     nop