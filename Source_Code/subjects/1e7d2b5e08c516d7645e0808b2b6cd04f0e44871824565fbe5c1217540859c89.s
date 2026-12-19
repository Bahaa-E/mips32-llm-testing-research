probe:
    addu  $v0, $a0, $a1          # low 32 bits of sum (always safe)
    sltu  $t0, $v0, $a0          # carry out: unsigned overflow if sum < a0
    move  $v1, $ra               # save return address
    jal   p_carry                # call helper to get carry in $v1
    nop                          # delay slot
    move  $v0, $v1               # return carry (0 or 1) in $v0
    jr    $ra                    # return to caller
    nop                          # delay slot

p_carry:
    sltu  $t0, $v0, $a0          # carry = 1 if unsigned sum wrapped
    move  $v1, $t0               # place carry in $v1
    jr    $ra                    # return to probe
    nop                          # delay slot