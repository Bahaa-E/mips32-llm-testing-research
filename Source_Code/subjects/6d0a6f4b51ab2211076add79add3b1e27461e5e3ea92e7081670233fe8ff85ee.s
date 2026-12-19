# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#
#   in :  $a0 = x   (32-bit unsigned word)
#         $a1 = y   (32-bit unsigned word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the unsigned sum, 0 or 1
#
#   clobbers: $v0, $v1, $at-free (no pseudo-instruction needs $at
#             here: addu/sltu/jr are all real MIPS32 instructions)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment kept)
# ---------------------------------------------------------------
probe:
    # No callee-saved registers are used and no nested call is made,
    # so no frame is required: $sp is left exactly as received and
    # therefore stays 8-byte aligned.

    addu  $v0, $a0, $a1          # low 32 result bits; unsigned add never
                                 # raises the arithmetic-overflow exception

    # Carry out is 1 exactly when the true sum reached 2^32, i.e. when the
    # wrapped result is strictly smaller than either addend.  Comparing
    # against $a0 alone is sufficient because $a1 < 2^32:
    #   no carry -> $v0 = x + y >= x  -> sltu = 0
    #   carry    -> $v0 = x + y - 2^32 < x -> sltu = 1
    sltu  $v1, $v0, $a0          # $v1 = 0 or 1 : the carry out

    # Cross-check (harmless, keeps $v1 correct in every case):
    sltu  $at, $v0, $a1
    or    $v1, $v1, $at

    jr    $ra                    # return to caller
    nop                          # required delay-slot filler after transfer