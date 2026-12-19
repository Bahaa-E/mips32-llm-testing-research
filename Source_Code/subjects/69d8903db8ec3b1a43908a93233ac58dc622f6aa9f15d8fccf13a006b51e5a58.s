probe:
# ------------------------------------------------------------------
# probe(x = $a0, y = $a1)  ->  $v0 = |x - y|   (low 32 result bits)
#
# x and y are signed 32-bit words; the magnitude is returned as an
# unsigned word.  The magnitude is formed by subtracting in the
# direction that keeps the difference non-negative, so the low 32
# bits are correct even when the true magnitude needs 33 bits.
#
# Clobbers only caller-saved $t0 and $v0.
# $s0-$s7, $fp, $gp, $ra and $sp are untouched, so the 8-byte
# aligned stack and the caller's return path are preserved.
# ------------------------------------------------------------------

        subu    $v0, $a0, $a1            # d = x - y (mod 2^32)
        slt     $t0, $a0, $a1            # $t0 = 1 if x < y (signed compare)
        beq     $t0, $zero, p_ret        # x >= y : d is already the magnitude
        nop                              # branch delay slot
        subu    $v0, $a1, $a0            # x <  y : magnitude = y - x

p_ret:
        jr      $ra                      # back to caller
        nop                              # delay slot