probe:
# ---------------------------------------------------------------------------
# probe  --  sign-extend the low 12 bits of its scalar argument.
#
#   in :  $a0 = x            (32-bit word)
#   out:  $v0 = sext(x[11:0]) (low 32 result bits)
#
#   clobbers: $v0 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment untouched)
# ---------------------------------------------------------------------------

    # ---- prologue ---------------------------------------------------------
    # No callee-saved register is touched and no stack frame is needed,
    # so $sp is never modified and stays 8-byte aligned for the caller.
    andi    $v0, $a0, 0x0FFF    # $v0 = x[11:0], zero-filled above bit 11

    # ---- body: sign extension of a 12-bit field ---------------------------
    sll     $v0, $v0, 20        # shift bit 11 up into bit 31 (the sign slot)
    sra     $v0, $v0, 20        # arithmetic shift right replicates the sign
                                # -> bits [31:12] = x[11], bits [11:0] = x[11:0]

    # ---- epilogue ---------------------------------------------------------
    # $ra, $sp, $gp, $fp and $s0-$s7 are all still exactly as received.
    jr      $ra                 # return to caller
    nop                         # explicit nop in the jump delay slot