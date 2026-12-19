# ---------------------------------------------------------------------------
# probe -- unsigned 32-bit addition with carry-out detection
#
# Entry : $a0 = x (32-bit unsigned word)
#         $a1 = y (32-bit unsigned word)
# Exit  : $v0 = low 32 bits of (x + y)          (the wrapped sum)
#         $v1 = carry out of bit 31, as 0 or 1
#
# Clobbers only caller-saved registers ($v0, $v1, $at-free).
# $s0-$s7, $fp, $gp, $ra and $sp are never written, so the 8-byte-aligned
# stack and the caller's return path are restored automatically.
# No stack frame is required, therefore no prologue/epilogue is emitted.
# ---------------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1           # low 32 result bits (overflow ignored)

        # Carry out test: an unsigned 32-bit add wraps exactly when the
        # truncated sum is strictly less than either operand.  Comparing the
        # sum against $a0 (x) therefore yields 1 iff bit 31 produced a carry.
        sltu    $v1, $v0, $a0           # $v1 = ( ($v0 < $a0) unsigned ) ? 1 : 0

        jr      $ra                     # return to caller
        nop                             # explicit nop in the branch delay slot