probe:
# ---------------------------------------------------------------------
# probe  --  sign-extend the low 12 bits of the argument
#
#   Prototype : int32_t probe(int32_t x)
#   In        : $a0 = x          (32-bit word, argument 1 of 1)
#   Out       : $v0 = sext12(x)  ==  sign_extend(x[11:0])
#
#   Clobbers  : $t0 only (caller-saved temporary, free to overwrite)
#   Preserves : $s0-$s7, $fp, $gp, $ra and $sp.  No saved register is
#               ever written and $sp is never modified, so the caller's
#               8-byte-aligned frame is left exactly as it was found.
#
#   Method    : mask away everything above bit 11, slide bit 11 into the
#               sign slot with a 20-bit left shift, then slide it back
#               down with an *arithmetic* right shift of 20.  SRA
#               replicates bit 11 across bits [31:12], which is exactly
#               the sign extension.  $v0 already holds the low 32 bits
#               of the result, so no extra truncation is required.
#
#   Examples  : 0x000007FF -> 0xFFFFFFFF      0x00000800 -> 0x00000800
#               0xDEADBEEF -> 0xFFFFFEEF      0x80000800 -> 0xFFFFF800
# ---------------------------------------------------------------------

        andi    $t0, $a0, 0x0FFF        # t0 = x[11:0], zero-extended
        sll     $t0, $t0, 20            # bit 11 -> bit 31 (sign position)
        sra     $v0, $t0, 20            # replicate sign into bits [31:12]

p_ret:                                  # single exit path
        jr      $ra                     # hand control back to the caller
        nop                             # explicit branch delay slot