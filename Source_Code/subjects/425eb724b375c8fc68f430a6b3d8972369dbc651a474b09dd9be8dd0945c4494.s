# =================================================================
# probe : sign-extend the low 12 bits of its scalar argument
#
#   in  : $a0 = x   (32-bit word)
#   out : $v0 = sign_extend_12(x)   (low 32 result bits)
#
#   clobbers : $t0, $a0, $v0  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned $sp
# =================================================================
probe:
    addiu   $sp, $sp, -8          # allocate frame, keeps $sp % 8 == 0
    sw      $ra, 4($sp)           # save caller return path
    sw      $a0, 0($sp)           # save x across the helper call

    lw      $a0, 0($sp)           # reload argument for the helper
    jal     p_sext12              # $v0 <- sign-extended low 12 bits
    nop                           # explicit nop after control transfer

    lw      $ra, 4($sp)           # restore caller return path
    addiu   $sp, $sp, 8           # restore 8-byte-aligned stack
    jr      $ra                   # back to caller
    nop                           # explicit nop after control transfer


# -----------------------------------------------------------------
# p_sext12 : helper routine (may overwrite caller-saved registers)
#
#   in  : $a0 = x
#   out : $v0 = sign_extend_12(x)
#   uses: $t0 only
# -----------------------------------------------------------------
p_sext12:
    sll     $t0, $a0, 20          # bits [11:0] shifted up into [31:20]
    sra     $v0, $t0, 20          # arithmetic shift right: replicate sign
    jr      $ra                   # return to caller
    nop                           # explicit nop after control transfer