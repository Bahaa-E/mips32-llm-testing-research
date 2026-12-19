# ---------------------------------------------------------------
# probe: unsigned absolute difference of two signed 32-bit words
#   in:  $a0 = x   (signed)
#        $a1 = y   (signed)
#   out: $v0 = |x - y|  (low 32 bits, unsigned interpretation)
#
# Clobbers only caller-saved $t0 and $v0.
# $s0-$s7, $fp, $gp, $sp and $ra are untouched, so the 8-byte
# aligned stack and the caller return path are preserved as-is.
# ---------------------------------------------------------------
probe:
        slt     $t0, $a0, $a1          # $t0 = 1 when x < y (signed compare)
        beq     $t0, $zero, p_ge       # x >= y  ->  subtract y from x
        nop                            # explicit delay-slot filler

        # ---- branch target: x < y, so |x - y| = y - x ----
        subu    $v0, $a1, $a0          # $v0 = y - x  (positive, no overflow)
        j       p_end                  # leave the procedure
        nop                            # explicit delay-slot filler

p_ge:
        # ---- fall-through path: x >= y, so |x - y| = x - y ----
        subu    $v0, $a0, $a1          # $v0 = x - y  (positive, no overflow)

p_end:
        jr      $ra                    # return to caller
        nop                            # explicit delay-slot filler