probe:
    li   $t0, 0               # $t0 = population count accumulator
    li   $t1, 32              # $t1 = bit iteration counter
    move $t2, $a0             # $t2 = working copy of input word

p_loop:
    andi $t3, $t2, 1          # isolate least significant bit
    add  $t0, $t0, $t3        # add bit value to accumulator
    srl  $t2, $t2, 1          # logical shift right to examine next bit
    addi $t1, $t1, -1         # decrement loop counter
    bne  $t1, $zero, p_loop   # repeat until all 32 bits processed
    nop                       # required delay-slot nop after branch

    move $v0, $t0             # return low 32 result bits in $v0
    jr   $ra                  # return to caller
    nop                       # required delay-slot nop after jump