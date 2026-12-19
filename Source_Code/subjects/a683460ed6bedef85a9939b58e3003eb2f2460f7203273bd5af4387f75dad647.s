probe:
    li      $v0, 0              # result accumulator
    li      $t0, 32             # bit counter
p_loop:
    sll     $t1, $a0, 31        # isolate source bit 0 into bit 31
    srl     $v0, $v0, 1         # shift result right, making room
    or      $v0, $v0, $t1       # place reversed bit
    srl     $a0, $a0, 1         # advance source word
    addi    $t0, $t0, -1        # decrement counter
    bne     $t0, $zero, p_loop  # repeat while bits remain
    nop                         # branch delay slot
    jr      $ra                 # return to caller
    nop                         # branch delay slot