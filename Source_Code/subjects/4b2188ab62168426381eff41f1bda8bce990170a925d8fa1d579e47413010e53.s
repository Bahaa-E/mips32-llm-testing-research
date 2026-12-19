probe:
        # ------------------------------------------------------------------
        # probe(x):  $a0 = x  (32-bit word)
        # returns   $v0 = sign-extended low 12 bits of x
        #
        # Clobbers caller-saved only: $t0-$t9, $a0-$a3, $v0-$v1, $at, $hi/$lo
        # Preserves: $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra
        # ------------------------------------------------------------------

        # ---- prologue ----------------------------------------------------
        addiu   $sp, $sp, -8          # 8-byte frame; $sp stays doubleword aligned
        sw      $ra, 4($sp)           # save caller return path
        sw      $a0, 0($sp)           # save argument x

        # ---- body --------------------------------------------------------
        lw      $a0, 0($sp)           # reload x
        jal     p_sext12              # $v0 = sext(x[11:0])
        nop                           # filled branch delay slot

        # ---- epilogue ----------------------------------------------------
        lw      $ra, 4($sp)           # restore caller return path
        addiu   $sp, $sp, 8           # restore 8-byte-aligned $sp
        jr      $ra                   # back to caller
        nop                           # filled branch delay slot

# --------------------------------------------------------------------------
# p_sext12:  helper - sign-extend the low 12 bits of $a0 into $v0
#            caller-saved registers only ($t0, $v0)
# --------------------------------------------------------------------------
p_sext12:
        sll     $t0, $a0, 20          # bits [11:0] -> bits [31:20]
        sra     $v0, $t0, 20          # replicate sign bit into bits [31:12]
        jr      $ra                   # return to probe
        nop                           # filled branch delay slot