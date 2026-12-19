probe:
# ---------------------------------------------------------------------
# probe  --  sign-extend the low 12 bits of x
#
#   in  : $a0 = x                (32-bit word, single scalar argument)
#   out : $v0 = low 32 result bits of sign_extend_12( x[11:0] )
#
#   clobbers : caller-saved only ($t0, $v0, transiently $ra)
#   preserves: $s0-$s7, $fp, $gp, $sp, $ra
#   stack    : 8-byte aligned on entry and on exit
# ---------------------------------------------------------------------
        addiu   $sp, $sp, -8              # open frame, keeps $sp 8-byte aligned
        sw      $ra, 0($sp)               # save caller return path
        jal     p_probe_sext12            # x already sits in $a0
        nop                               # explicit delay-slot filler
        lw      $ra, 0($sp)               # restore caller return path
        addiu   $sp, $sp, 8               # restore 8-byte-aligned stack
        jr      $ra                       # tail return to caller
        nop                               # explicit delay-slot filler


# ---------------------------------------------------------------------
# p_probe_sext12  --  helper (uses caller-saved registers only)
#
#   in  : $a0 = x
#   out : $v0 = sign_extend_12( x[11:0] )
#
#   x[11:0] is moved to bits [31:20]; an arithmetic shift right by 20
#   then replicates bit 11 (the 12-bit sign) across bits [31:20].
#   Bits above 11 of x are discarded, so the result is the low 32 bits
#   of the correctly sign-extended 12-bit value.
# ---------------------------------------------------------------------
p_probe_sext12:
        sll     $t0, $a0, 20              # bits [11:0] -> bits [31:20]
        sra     $v0, $t0, 20              # sign-extend from bit 11
        jr      $ra                       # return to probe
        nop                               # explicit delay-slot filler