probe:
# ------------------------------------------------------------------
# probe:  smallest k such that 2^k >= x
#   in :  $a0 = x        (1 <= x <= 0x7FFFFFFF)
#   out:  $v0 = k        (0 <= k <= 31)
#   clobbers caller-saved $t0-$t7 only; $s0-$s7, $fp, $gp, $ra,
#   and the 8-byte-aligned stack are untouched (pure leaf routine).
#
# Binary (lower-bound) search on k in [0,31]:
#   invariant: 2^hi >= x  and  answer is in [lo,hi]
# ------------------------------------------------------------------

    addiu $t0, $zero, 0          # $t0 = lo = 0
    addiu $t1, $zero, 31         # $t1 = hi = 31   (2^31 = 0x80000000 > INT_MAX)
    addiu $t4, $zero, 1          # $t4 = 1  (power-of-two base)

p_probe_loop:
    sltu  $t2, $t0, $t1          # $t2 = (lo < hi) ?
    beq   $t2, $zero, p_probe_done
    nop                          # delay slot

    add   $t3, $t0, $t1          # $t3 = lo + hi
    srli  $t3, $t3, 1            # $t3 = mid = (lo + hi) / 2   (floor)
    sllv  $t5, $t4, $t3          # $t5 = 1 << mid = 2^mid      (mid <= 31)
    sltu  $t6, $t5, $a0          # $t6 = (2^mid < x) ?  unsigned: x > 0
    bne   $t6, $zero, p_probe_up
    nop                          # delay slot

    # 2^mid >= x  ->  mid is feasible: hi = mid
    add   $t1, $t3, $zero
    j     p_probe_loop
    nop                          # delay slot

p_probe_up:
    # 2^mid < x  ->  mid is too small: lo = mid + 1
    addiu $t0, $t3, 1
    j     p_probe_loop
    nop                          # delay slot

p_probe_done:
    add   $v0, $t0, $zero        # lo == hi == answer
    jr    $ra
    nop                          # delay slot