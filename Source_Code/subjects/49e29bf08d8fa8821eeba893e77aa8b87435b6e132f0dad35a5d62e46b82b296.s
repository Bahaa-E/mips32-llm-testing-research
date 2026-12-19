probe:
# ---------------------------------------------------------------------
# probe : sign-extend the low 12 bits of the scalar argument.
#
#   in  : $a0 = x          (32-bit word)
#   out : $v0 = sext(x[11:0])   (low 32 result bits)
#
# Register discipline:
#   * Only caller-saved temporaries ($t0) are written; $at is not used.
#   * $s0-$s7, $fp and $gp are never written, so no save/restore is needed.
#   * $sp is never written, so the caller's 8-byte-aligned stack frame is
#     left exactly as it was found.
#   * The single control transfer is the tail return through $ra, and it
#     is followed by an explicit nop in its delay slot.
# ---------------------------------------------------------------------

        andi    $t0, $a0, 0x0FFF         # $t0 = x[11:0], zero-extended to 32 bits

        sll     $t0, $t0, 20             # place field bit 11 into bit 31 (the sign slot)
        sra     $v0, $t0, 20             # arithmetic right shift replicates sign into [31:12]

        jr      $ra                      # return to caller (caller-saved path intact)
        nop                              # explicit delay-slot filler