# probe: reverse all 32 bits of $a0, result in $v0
# Uses only caller-saved temporaries ($t0-$t2); $s0-$s7, $fp, $gp untouched.
# Stack is never touched, so 8-byte alignment and caller return path are intact.

probe:
    move    $t1, $a0             # $t1 = source word to be reversed
    li      $t0, 32              # bit counter
    move    $v0, $zero           # $v0 = reversed result accumulator

p_probe_loop:
    sll     $v0, $v0, 1          # make room for next bit in result
    and     $t2, $t1, 1          # isolate low bit of source
    or      $v0, $v0, $t2        # append that bit to result
    srl     $t1, $t1, 1          # advance to next source bit
    addi    $t0, $t0, -1         # decrement counter
    bne     $t0, $zero, p_probe_loop
    nop                         # delay slot after branch

    jr      $ra                  # return to caller
    nop                         # delay slot after jump