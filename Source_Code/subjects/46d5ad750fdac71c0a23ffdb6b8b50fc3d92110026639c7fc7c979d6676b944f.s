probe:
    li      $v0, 0              # result accumulator = 0
    li      $t0, 32             # bit counter = 32
p_loop:
    andi    $t1, $a0, 1         # isolate least significant bit
    add     $v0, $v0, $t1       # add it to the population count
    sra     $a0, $a0, 1         # shift word right by one (logical value, sign irrelevant)
    addi    $t0, $t0, -1        # decrement bit counter
    bne     $t0, $zero, p_loop  # loop while bits remain
     nop                        # delay-slot nop
    jr      $ra                 # return to caller
     nop                        # delay-slot nop