probe:
# ------------------------------------------------------------------
# probe(x, lo, hi)  ->  clamp(x, lo, hi)
#
#   $a0 = x    (32-bit word, interpreted signed)
#   $a1 = lo   (32-bit word, interpreted signed)
#   $a2 = hi   (32-bit word, interpreted signed)   invariant: lo <= hi
#
#   $v0 = low 32 bits of the clamped value:
#          x <  lo  ->  lo
#          x >  hi  ->  hi
#          otherwise -> x
#
# Clobbers only caller-saved $v0 and $t0.
# $s0-$s7, $fp, $gp, $ra and $sp are never modified, so the
# 8-byte-aligned stack and the caller return path stay intact.
# No stack frame is needed, hence nothing has to be restored.
# ------------------------------------------------------------------

    move    $v0, $a0             # default result: x
    slt     $t0, $a0, $a1        # $t0 = 1 when x < lo (signed)
    beq     $t0, $zero, p_probe_hi
    nop                          # explicit delay-slot nop

    move    $v0, $a1             # x < lo  ->  result = lo
    j       p_probe_ret
    nop                          # explicit delay-slot nop

p_probe_hi:
    slt     $t0, $a2, $a0        # $t0 = 1 when hi < x (signed)
    beq     $t0, $zero, p_probe_ret
    nop                          # explicit delay-slot nop

    move    $v0, $a2             # x > hi  ->  result = hi

p_probe_ret:
    jr      $ra                  # return to caller
    nop                          # explicit delay-slot nop