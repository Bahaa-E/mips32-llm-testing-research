# ---------------------------------------------------------------------------
# probe - unsigned 32-bit addition with carry-out extraction
#
# Entry:  $a0 = x   (unsigned 32-bit word)
#         $a1 = y   (unsigned 32-bit word)
# Exit:   $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the unsigned sum, 0 or 1
#
# Clobbers only caller-saved $v0, $v1.
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are left untouched,
# so no frame is built and nothing has to be restored.
# ---------------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1          # low 32 result bits; addu never traps
        sltu    $v1, $v0, $a0          # unsigned wrap <=> sum < x  => carry
        jr      $ra                    # return to caller
        nop                            # delay slot filler after control transfer