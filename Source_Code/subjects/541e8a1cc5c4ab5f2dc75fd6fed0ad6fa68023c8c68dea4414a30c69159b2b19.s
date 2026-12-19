probe:
    # $a0 = x (signed), $a1 = y (signed)
    # $v0 = low 32 bits of |x - y|
    # No callee-saved register ($s0-$s7, $fp, $gp) is touched.
    # No stack frame is created, so $sp keeps its 8-byte alignment
    # and $ra is returned unmodified.

    subu    $v0, $a0, $a1       # d = x - y  (mod 2^32, wrap-around safe)
    bltz    $v0, p_probe_neg    # signed d < 0 ?
    nop                         # branch delay slot

    jr      $ra                 # d >= 0 : |x - y| = d
    nop                         # jump delay slot

p_probe_neg:
    subu    $v0, $zero, $v0     # d < 0 : |x - y| = -d (two's complement)
    jr      $ra                 # return low 32 bits
    nop                         # jump delay slot