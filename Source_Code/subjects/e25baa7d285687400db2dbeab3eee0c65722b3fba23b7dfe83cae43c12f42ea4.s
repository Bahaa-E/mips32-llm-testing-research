probe:
    move  $t0, $a0          # copy of input word
    li    $t1, 0            # reversed result accumulator
    li    $t2, 32           # bit counter
p_loop:
    andi  $t3, $t0, 1       # extract least-significant bit of input
    sll   $t1, $t1, 1       # shift accumulator left
    or    $t1, $t1, $t3     # append extracted bit
    srl   $t0, $t0, 1       # advance to next input bit
    addi  $t2, $t2, -1      # decrement counter
    bne   $t2, $zero, p_loop
    nop                     # delay-slot nop after branch
    move  $v0, $t1          # return reversed word
    jr    $ra               # return to caller
    nop                     # delay-slot nop after jump