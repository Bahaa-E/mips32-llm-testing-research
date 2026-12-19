# -----------------------------------------------------------------------
# probe - unsigned 32-bit addition with carry-out detection
#
# Entry : $a0 = x (32-bit unsigned word)
#         $a1 = y (32-bit unsigned word)
# Exit  : $v0 = low 32 bits of (x + y)          (wrapped sum)
#         $v1 = carry out of the addition, 0 or 1
#
# Clobbers only caller-saved registers ($v0, $v1, $at-free code).
# $s0-$s7, $fp, $gp are never written, so no save/restore is required.
# $sp is never modified, therefore the caller's 8-byte-aligned stack
# frame is left exactly as it was found.
# -----------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1          # $v0 = (x + y) mod 2^32, no overflow trap

        # Carry-out test: an unsigned 32-bit add wraps iff the wrapped
        # result is strictly smaller than either operand.  Comparing the
        # sum against x is sufficient and yields 1 exactly on carry.
        sltu    $v1, $v0, $a0          # $v1 = ($v0 < x) ? 1 : 0  -> carry out

        jr      $ra                    # return through the caller's return path
        nop                            # explicit delay-slot filler