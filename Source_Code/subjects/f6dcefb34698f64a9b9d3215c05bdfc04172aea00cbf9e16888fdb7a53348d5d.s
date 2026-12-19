probe:
    # If input is zero, return 32
    beq $a0, $zero, p_ret32
     nop

    # Initialize counter
    li  $t0, 0

    # Shift right one bit at a time, checking LSB
p_loop:
    andi $t1, $a0, 1
    bne  $t1, $zero, p_done
     nop
    addi $t0, $t0, 1
    srli $a0, $a0, 1
    bne  $a0, $zero, p_loop
     nop

    # All 32 bits were zero (shouldn't reach here given initial check, but safe)
    li   $t0, 32
    j    p_done
     nop

p_ret32:
    li   $t0, 32

p_done:
    move $v0, $t0
    jr   $ra
     nop