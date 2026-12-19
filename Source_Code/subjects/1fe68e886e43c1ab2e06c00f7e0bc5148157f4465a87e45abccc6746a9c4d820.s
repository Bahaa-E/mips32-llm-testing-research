# ---------------------------------------------------------------------------
# probe -- unsigned 32-bit addition with carry-out detection
#
# Entry : $a0 = x  (32-bit unsigned word)
#         $a1 = y  (32-bit unsigned word)
# Exit  : $v0 = low 32 result bits of (x + y)
#         $v1 = carry out of the addition, 0 or 1
#
# Clobbers only caller-saved $v0, $v1 (plus nothing else).
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp are left untouched,
# so the caller's frame and return path are restored exactly as found.
# ---------------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1          # low 32 bits of the sum; hardware carry discarded
        sltu    $v1, $v0, $a0          # unsigned wrap <=> (x+y) mod 2^32 < x  => carry = 1
        # $v1 is now exactly 0 or 1; no branch used, so no delay slot to fill here

        jr      $ra                    # tail back to the caller
        nop                            # explicit filler in the branch delay slot