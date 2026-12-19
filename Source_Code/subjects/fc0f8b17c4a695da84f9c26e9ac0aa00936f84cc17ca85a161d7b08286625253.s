probe:
    li      $v0, $zero          # result accumulator, start at 0
    li      $t0, 32             # bit counter = 32

p_loop:
    sll     $v0, $v0, 1         # shift result left to make room
    and     $t1, $a0, 1         # isolate low bit of input word
    or      $v0, $v0, $t1       # append that bit to result
    srl     $a0, $a0, 1         # advance input to next bit
    addi    $t0, $t0, -1        # decrement counter
    bne     $t0, $zero, p_loop  # repeat until all 32 bits processed
    nop

p_done:
    jr      $ra                 # return to caller
    nop