probe:
# ------------------------------------------------------------------
# probe : decimal digit count of abs(x), x = $a0 (32-bit word)
#         abs(0) counts as one digit; result (low 32 bits) in $v0
#
# Clobbers only caller-saved $t0-$t3, $a0, $v0.
# $s0-$s7, $fp, $gp, $ra and $sp are never modified, so the
# 8-byte-aligned stack and the caller return path are intact.
# No stack frame is required: the whole computation is register based.
# ------------------------------------------------------------------

    srl    t0, a0, 31          # t0 = sign bit of x (0 => x >= 0)
    beq    t0, zero, p_pos     # branch on non-negative input
    nop                        # explicit delay-slot filler

    neg    t1, a0              # x < 0 : t1 = -x, taken as an unsigned
                               # magnitude (0x80000000 -> 2147483648)
    j      p_mag               # skip the positive case
    nop                        # explicit delay-slot filler

p_pos:
    move   t1, a0              # x >= 0 : magnitude is x itself

p_mag:
    li     t3, 0               # t3 = digit counter
    beq    t1, zero, p_done    # zero has exactly one digit
    nop                        # explicit delay-slot filler

    li     t2, 10              # t2 = decimal divisor

p_loop:
    addi   t3, t3, 1           # one more decimal digit consumed
    divu   t1, t2              # unsigned divide: t1 / 10
    mflo   t1                  # quotient back into t1 (remainder unused)
    bne    t1, zero, p_loop    # repeat while a nonzero quotient remains
    nop                        # explicit delay-slot filler

p_done:
    move   v0, t3              # low 32 bits of the digit count
    jr     ra                  # return to caller
    nop                        # explicit delay-slot filler