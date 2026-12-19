probe:
# ---------------------------------------------------------------------------
# probe : alternating digit sum of |x|, units digit taken with a '+' sign.
#
#   in  : $a0 = x                (32-bit word)
#   out : $v0 = d0 - d1 + d2 - d3 + ...   (low 32 result bits)
#
# Only caller-saved registers are used ($t0-$t5, $v0), so $s0-$s7, $fp, $gp,
# $ra and the 8-byte-aligned $sp are left exactly as they were found and the
# caller return path is restored by the final jr $ra.
# ---------------------------------------------------------------------------

    bltz   $a0, p_negate              # x < 0 ?
    nop

p_positive:
    move   $t0, $a0                   # magnitude = x
    j      p_setup
    nop

p_negate:
    subu   $t0, $zero, $a0            # magnitude = -x
                                      # (0x80000000 stays 0x80000000 and is
                                      #  read as unsigned 2147483648 below)

p_setup:
    li     $t1, 10                    # decimal divisor
    li     $v0, 0                     # accumulator for '+' positions
    li     $t2, 0                     # accumulator for '-' positions
    li     $t5, 0                     # parity: 0 = add, 1 = subtract

p_loop:
    divu   $t0, $t1                   # unsigned $t0 / 10, remainder in HI
    mfhi   $t3                        # $t3 = next digit (units digit first)
    mflo   $t0                        # $t0 = remaining higher digits

    beq    $t5, $zero, p_accumulate   # parity even -> add this digit
    nop

p_subtract:
    subu   $t2, $t2, $t3              # odd position: accumulate the negative
    j      p_advance
    nop

p_accumulate:
    addu   $v0, $v0, $t3              # even position: accumulate the positive

p_advance:
    xori   $t5, $t5, 1                # flip the sign for the next digit
    bne    $t0, $zero, p_loop         # any digits left?
    nop

    subu   $v0, $v0, $t2              # result = (+digits) - (-digits)

    jr     $ra                        # return to caller, stack untouched
    nop