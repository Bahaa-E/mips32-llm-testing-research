probe:
    li      $v0, 0              # result accumulator
    li      $t0, 32             # bit counter
p_loop:
    beq     $t0, $zero, p_done  # all 32 bits processed?
    nop
    and     $t1, $a0, 1         # isolate LSB of input word
    sll     $v0, $v0, 1         # make room in result
    or      $v0, $v0, $t1       # append reversed bit
    srl     $a0, $a0, 1         # advance to next input bit
    addi    $t0, $t0, -1        # decrement counter
    j       p_loop              # repeat
    nop
p_done:
    jr      $ra                 # return to caller
    nop