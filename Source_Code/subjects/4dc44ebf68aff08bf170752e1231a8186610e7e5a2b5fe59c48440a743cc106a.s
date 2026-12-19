probe:
# ---------------------------------------------------------------
# probe: unsigned absolute difference of two signed 32-bit words
#   in : $a0 = x (signed), $a1 = y (signed)
#   out: $v0 = low 32 bits of |x - y| (unsigned interpretation)
#   clobbers: $v0 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment kept)
# ---------------------------------------------------------------

        subu    $v0, $a0, $a1         # d = x - y, wrapping 32-bit signed delta
                                      # (subu: no overflow trap, low 32 bits kept)

        bltz    $v0, p_neg            # signed test: d < 0 ?
        nop                           # branch delay slot

        # --- d >= 0 : result is already d ---
        jr      $ra                   # return to caller
        nop                           # branch delay slot

p_neg:
        # --- d < 0 : result is -d ---
        # subu handles the extreme case d = 0x80000000, where -d
        # wraps back to 0x80000000 (unsigned 2147483648), which is
        # exactly the required low-32-bit magnitude.
        subu    $v0, $zero, $v0       # $v0 = 0 - d = |d|
        jr      $ra                   # return to caller
        nop                           # branch delay slot