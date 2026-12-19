probe:
    li    $v0, 0                 # result accumulator
    li    $t0, 32                # bit counter
p_loop:
    beq   $t0, $zero, p_done     # exit when all 32 bits processed
    nop
    and   $t1, $a0, 1            # extract LSB of input
    sll   $v0, $v0, 1            # shift result left to make room
    or    $v0, $v0, $t1          # append extracted bit
    srl   $a0, $a0, 1            # advance input toward LSB
    addi  $t0, $t0, -1           # decrement counter
    j     p_loop
    nop
p_done:
    jr    $ra                    # return to caller
    nop