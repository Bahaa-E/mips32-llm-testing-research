probe:
# ---------------------------------------------------------------------
# probe: alternating digit sum of |x|, x = 32-bit word in $a0.
#        Units digit is added, tens digit subtracted, hundreds added, ...
#        Low 32 result bits are returned in $v0.
#
# Only caller-saved temporaries ($t0-$t5) and $v0 are used, so
# $s0-$s7, $fp, $gp, $sp (8-byte aligned) and $ra (return path) are
# never disturbed and need no save/restore.
# ---------------------------------------------------------------------

    sra   $t2, $a0, 31          # mask = (x < 0) ? -1 : 0
    xor   $t0, $a0, $t2         # x ^ mask
    subu  $t0, $t0, $t2         # n = |x|  (treated as unsigned word)

    li    $t1, 10               # decimal divisor
    li    $v0, 0                # running alternating sum
    li    $t3, 0                # sign flag: 0 = add, 1 = subtract

p_probe_loop:
    beqz  $t0, p_probe_done     # quotient exhausted -> all digits done
    nop                         # branch delay slot

    divu  $t0, $t1              # LO = n / 10 , HI = n % 10
    mflo  $t0                   # n /= 10
    mfhi  $t2                   # digit = n % 10

    subu  $t4, $zero, $t3       # mask = -flag  (0 or -1)
    xor   $t5, $t2, $t4         # digit ^ mask
    subu  $t5, $t5, $t4         # +digit when flag=0, -digit when flag=1
    addu  $v0, $v0, $t5         # accumulate signed digit

    xori  $t3, $t3, 1           # flip sign for the next digit
    j     p_probe_loop
    nop                         # jump delay slot

p_probe_done:
    jr    $ra                   # back to caller
    nop                         # jump delay slot