probe:
# ------------------------------------------------------------------
# probe(x, lo, hi) -> low 32 bits of clamp(x, lo, hi)
#
#   $a0 = x    (32-bit word, interpreted signed)
#   $a1 = lo   (signed, lo <= hi guaranteed)
#   $a2 = hi   (signed)
#   $v0 = result (low 32 bits)
#
# Clobbers only the caller-saved $t0.  $s0-$s7, $fp, $gp, $ra and
# $sp are never written, so the 8-byte-aligned stack pointer and the
# caller return path are left exactly as they were found.
# No stack frame is required: the clamp is a two-step select.
# ------------------------------------------------------------------

    move    $v0, $a0            # candidate = x
    slt     $t0, $v0, $a1       # $t0 = 1 when x < lo (signed)
    beq     $t0, $zero, p_have_lo
     nop                        # delay slot: nothing to do

    move    $v0, $a1            # x < lo  ->  result = lo
    j       p_have_hi
     nop                        # delay slot: nothing to do

p_have_lo:
    nop                         # landing pad / delay slot filler

p_have_hi:
    slt     $t0, $a2, $v0       # $t0 = 1 when hi < x (signed)
    beq     $t0, $zero, p_done
     nop                        # delay slot: nothing to do

    move    $v0, $a2            # x > hi  ->  result = hi

p_done:
    jr      $ra                 # return to caller
     nop                        # delay slot: nothing to do