# ------------------------------------------------------------------
# probe : decimal digit count of abs(x)
#   in  : $a0 = x  (32-bit word, signed)
#   out : $v0 = number of decimal digits of |x|   (zero -> 1 digit)
#   uses only caller-saved registers ($t0-$t3, $v0), so $s0-$s7,
#   $fp, $gp and the 8-byte-aligned $sp are left untouched.
# ------------------------------------------------------------------
probe:
        # ---- $t0 = |x| taken as an unsigned magnitude -------------
        #      (branch-free; also correct for x = 0x80000000, whose
        #       magnitude 2147483648 does not fit in a signed word)
        sra   $t1, $a0, 31              # $t1 = 0 if x >= 0, -1 if x < 0
        xor   $t0, $a0, $t1             # conditional bitwise complement
        subu  $t0, $t0, $t1             # conditional +1  -> unsigned |x|

        # ---- count decimal digits of the unsigned value in $t0 ----
        li    $v0, 1                    # every value has at least one digit
        li    $t2, 10                   # current power-of-ten divisor

p_probe_loop:
        sltu  $t3, $t0, $t2             # $t3 = 1 when $t0 < 10^k  (done)
        bne   $t3, $zero, p_probe_done
        nop                             # explicit nop after branch

        addiu $v0, $v0, 1               # one more digit
        divu  $t0, $t2                  # $t0 = $t0 / 10  (unsigned)
        mflo  $t0
        j     p_probe_loop
        nop                             # explicit nop after jump

p_probe_done:
        jr    $ra                       # return to caller
        nop                             # explicit nop after jump