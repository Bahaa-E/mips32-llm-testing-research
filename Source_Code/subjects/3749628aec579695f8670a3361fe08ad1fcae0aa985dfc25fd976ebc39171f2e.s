# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#
#   in :  $a0 = x   (32-bit unsigned word)
#         $a1 = y   (32-bit unsigned word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the addition, 0 or 1
#
#   clobbers: $v0, $v1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte alignment untouched)
#   no stack frame is needed, so the caller's return path is intact
# ---------------------------------------------------------------
probe:
    addu    $v0, $a0, $a1          # $v0 = (x + y) mod 2^32, no overflow trap

    # Unsigned carry out is exactly the "wrap around" case:
    # the truncated sum is strictly smaller than either operand
    # iff the true sum exceeded 2^32 - 1.
    sltu    $v1, $v0, $a0          # $v1 = 1 if carry out, else 0

    jr      $ra                    # return to caller
    nop                            # delay slot filler