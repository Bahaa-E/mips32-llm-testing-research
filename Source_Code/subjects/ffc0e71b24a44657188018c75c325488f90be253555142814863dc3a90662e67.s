probe:
# probe(x, y): exact absolute difference |x - y| of two signed 32-bit words,
# low 32 result bits returned in $v0.
#   $a0 = x (signed), $a1 = y (signed)
# Clobbers only caller-saved $t0/$t1 and writes $v0.
# $sp (8-byte aligned), $ra, $s0-$s7, $fp, $gp are left untouched.

    subu  $t0, $a0, $a1          # t0 = (x - y) mod 2^32  (candidate magnitude)
    slt   $t1, $a0, $a1          # t1 = 1 iff x <s y : sign of the true 64-bit
                                 # difference X - Y (sign-extended operands),
                                 # so it is exact even when x - y overflows
    beq   $t1, $zero, p_nonneg   # x >=s y  ->  difference is non-negative
    nop

    subu  $v0, $a1, $a0          # negative case: |x - y| = y - x (mod 2^32)
    j     p_ret                  # done
    nop

p_nonneg:
    move  $v0, $t0               # non-negative case: |x - y| = x - y

p_ret:
    jr    $ra                    # return through the saved caller link
    nop