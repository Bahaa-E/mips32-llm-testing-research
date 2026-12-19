probe:
    # Reverse all 32 bits of $a0, result in $v0.
    # Uses only caller-saved registers ($t0-$t2, $v0),
    # so $s0-$s7, $fp, $gp and the stack are untouched.

    li   $t0, 32              # bit counter
    li   $v0, 0               # result accumulator
    move $t1, $a0             # working copy of input

p_loop:
    beq  $t0, $zero, p_done   # all 32 bits processed?
    nop

    andi $t2, $t1, 1          # extract lowest bit of input
    sll  $v0, $v0, 1          # make room in result
    or   $v0, $v0, $t2        # append bit (reverses order)
    srl  $t1, $t1, 1          # advance through input
    addi $t0, $t0, -1         # decrement counter

    j    p_loop               # next bit
    nop

p_done:
    jr   $ra                  # return to caller
    nop