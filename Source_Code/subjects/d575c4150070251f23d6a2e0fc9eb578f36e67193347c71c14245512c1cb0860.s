probe:
    # Reverse all 32 bits of the word in $a0.
    # Result returned in $v0.
    # Uses only caller-saved temporaries ($t0-$t1), so $s0-$s7,
    # $fp, $gp and the 8-byte-aligned stack are left untouched.

    li   $v0, 0              # result accumulator = 0
    li   $t0, 32             # loop counter = 32 iterations

p_loop:
    sll  $v0, $v0, 1         # make room: shift result left by 1
    andi $t1, $a0, 0x1       # isolate low bit of input
    or   $v0, $v0, $t1       # append that bit to result
    srl  $a0, $a0, 1         # advance through input bits (caller-saved)
    addi $t0, $t0, -1        # decrement counter
    bne  $t0, $zero, p_loop  # repeat while counter != 0
    nop                      # delay slot after branch

    jr   $ra                 # return to caller
    nop                      # delay slot after jump