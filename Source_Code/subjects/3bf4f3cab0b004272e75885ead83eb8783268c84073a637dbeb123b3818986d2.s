probe:
# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#   in :  $a0 = x   (32-bit word)
#         $a1 = y   (32-bit word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the unsigned sum, 0 or 1
#   clobbers: $v0, $v1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (stack untouched,
#              therefore still 8-byte aligned on entry and exit)
# ---------------------------------------------------------------

    addu    $v0, $a0, $a1          # low 32 result bits; addu never traps
                                   # (add would raise an overflow exception)

    sltu    $v1, $v0, $a0          # unsigned carry test: the 32-bit sum can
                                   # only wrap if it became smaller than an
                                   # operand, so $v1 = 1 iff carry out, else 0

    # No $s0-$s7 / $fp / $gp writes were performed, no stack frame was
    # allocated, and $ra was never overwritten, so the caller's return
    # path and the 8-byte-aligned stack are already intact.

    jr      $ra                    # return to caller
    nop                            # explicit nop in the branch/jump delay slot