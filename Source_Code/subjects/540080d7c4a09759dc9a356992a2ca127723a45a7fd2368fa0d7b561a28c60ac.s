# ---------------------------------------------------------------------------
# probe : unsigned absolute difference of the signed 32-bit words in $a0 (x)
#         and $a1 (y).  The magnitude |x - y| is returned in $v0 (low 32 bits).
#
# Clobbers : $v0 only (no $t* / $at needed)
# Preserves: $s0-$s7, $fp, $gp, $ra, and $sp (stack is never touched, so the
#            caller's 8-byte alignment is left exactly as it was found)
# ---------------------------------------------------------------------------
probe:
        subu    $v0, $a0, $a1        # d = x - y   (mod 2^32, wrapping)
        bltz    $v0, p_probe_neg     # signed d < 0 ?  -> need two's complement
        nop                          # explicit nop after control transfer

p_probe_ret:
        jr      $ra                  # return |x - y| in $v0
        nop                          # explicit nop after control transfer

p_probe_neg:
        subu    $v0, $0, $v0         # d = 0 - d    (two's complement negate)
        jr      $ra                  # return |x - y| in $v0
        nop                          # explicit nop after control transfer