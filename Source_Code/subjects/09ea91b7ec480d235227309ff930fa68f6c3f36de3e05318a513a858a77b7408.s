probe:
    li    $t0, 32                  # loop counter (32 bits)
    move  $v0, $zero               # result accumulator
p_loop:
    beq   $t0, $zero, p_done       # all bits processed?
    nop                            # delay slot after branch
    andi  $t1, $a0, 0x0001         # extract LSB of source word
    sll   $t1, $t1, 31             # move it to MSB of result
    or    $v0, $v0, $t1            # accumulate reversed bit
    srl   $a0, $a0, 1              # logical right shift source
    addi  $t0, $t0, -1             # decrement counter
    j     p_loop                   # next bit
    nop                            # delay slot after jump
p_done:
    jr    $ra                      # return to caller
    nop                            # delay slot after return