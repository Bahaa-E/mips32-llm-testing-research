# ------------------------------------------------------------------
# probe : decimal digit count of abs(x)
#   in  : $a0 = x  (32-bit signed word)
#   out : $v0 = number of decimal digits of |x|  (low 32 bits)
#         zero counts as one digit
#   uses: only $t0-$t2 (caller-saved scratch)
#   keeps: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment untouched)
# ------------------------------------------------------------------
probe:
    bltz   $a0, p_negate          # x < 0 ?  take magnitude
    nop
    move   $t0, $a0               # m = x   (already >= 0)
    j      p_count
    nop

p_negate:
    subu   $t0, $zero, $a0        # m = -x  (unsigned; 0x80000000 -> 2^31)

p_count:
    li     $t1, 0                 # digit counter = 0
    li     $t2, 10                # decimal divisor
    beq    $t0, $zero, p_done     # m == 0 -> exactly one digit
    nop

p_loop:
    divu   $t0, $t2               # LO = m / 10 , HI = m % 10
    mflo   $t0                    # m = m / 10
    addiu  $t1, $t1, 1            # one more decimal digit
    bne    $t0, $zero, p_loop     # keep going while digits remain
    nop

p_done:
    move   $v0, $t1               # low 32 result bits
    jr     $ra                    # back to caller (stack untouched)
    nop