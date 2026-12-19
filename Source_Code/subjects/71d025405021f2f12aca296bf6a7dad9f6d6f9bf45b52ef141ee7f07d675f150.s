probe:
# ---------------------------------------------------------------------
# probe -- sign-extend the low 12 bits of its scalar argument
#
#   entry : $a0 = x   (32-bit word)
#   exit  : $v0 = sign_extend_12(x)   (low 32 result bits)
#
#   x = 0x?????ABC  ->  $v0 = 0xFFFFFABC  when ABC >= 0x800
#                       $v0 = 0x00000ABC  when ABC <  0x800
#
#   Preserved : $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
#   Clobbered : $t0, $v0 (result), $a0-$a3 (caller-saved, via helper)
# ---------------------------------------------------------------------
        addiu   $sp, $sp, -8            # 8-byte frame -> alignment kept
        sw      $ra, 4($sp)             # save caller return path
        sw      $a0, 0($sp)             # stash argument across the call

        lw      $a0, 0($sp)             # reload x
        jal     p_sext12                # $v0 <- sext12($a0)
        nop                             # explicit nop in the delay slot

        lw      $ra, 4($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # restore 8-byte-aligned stack
        jr      $ra                     # back to caller
        nop                             # explicit nop in the delay slot


# ---------------------------------------------------------------------
# p_sext12 -- helper: $v0 = sign-extended low 12 bits of $a0
# Clobbers only caller-saved registers ($t0 used here).
# ---------------------------------------------------------------------
p_sext12:
        sll     $t0, $a0, 20            # bits [11:0] -> bits [31:20]
        sra     $t0, $t0, 20            # arithmetic shift replicates sign bit
        move    $v0, $t0                # result in the return register
        jr      $ra                     # return to probe
        nop                             # explicit nop in the delay slot