# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#
#   in :  $a0 = x   (32-bit unsigned word)
#         $a1 = y   (32-bit unsigned word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the 32-bit sum, 0 or 1
#
#   clobbers: $v0, $v1 only (both caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $sp, $ra
# ---------------------------------------------------------------
probe:
    # $v0 = (x + y) mod 2^32
    # addu is used instead of add so that the arithmetic overflow
    # exception is never raised; the wrap-around is the value we want.
    addu  $v0, $a0, $a1

    # Carry detection:
    #   no carry  -> $v0 == x + y, so $v0 >= $a0        -> sltu = 0
    #   carry     -> $v0 == x + y - 2^32 < $a0         -> sltu = 1
    # (equivalently: the truncated sum wrapped below the first operand)
    sltu  $v1, $v0, $a0

    # No stack frame was created and no saved register was modified,
    # so $sp keeps its incoming 8-byte-aligned value and the caller's
    # return path is untouched.

    jr    $ra
    nop                             # delay-slot filler after control transfer