probe:
    li    $v0, 0                  # running population count
    li    $t0, 32                 # bit counter
p_probe_loop:
    andi  $t1, $a0, 1             # isolate least-significant bit
    add   $v0, $v0, $t1           # accumulate into result
    srl   $a0, $a0, 1             # shift next bit into LSB position
    addi  $t0, $t0, -1            # decrement bit counter
    bnez  $t0, p_probe_loop       # continue while counter != 0
    nop                           # branch delay slot
    jr    $ra                     # return to caller
    nop                           # return delay slot