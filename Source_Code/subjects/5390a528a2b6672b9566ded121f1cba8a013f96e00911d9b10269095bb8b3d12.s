# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out
#
#   in :  $a0 = x   (32-bit unsigned word)
#          $a1 = y   (32-bit unsigned word)
#   out:  $v0 = low 32 bits of (x + y)
#          $v1 = carry out of the addition, 0 or 1
#
#   clobbers: $a0-$a3, $t0-$t9, $v0, $v1  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte aligned)
# ---------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8          # open frame, keeps $sp 8-byte aligned
        sw      $ra, 4($sp)           # save caller return path

        # ---- low 32 result bits ---------------------------------
        addu    $v0, $a0, $a1         # wrap-around sum, no overflow trap

        # ---- carry out ------------------------------------------
        # The unsigned sum wrapped iff the truncated result is
        # strictly smaller than either addend.
        sltu    $v1, $v0, $a0         # $v1 = 1 when carry out, else 0

        # ---- close frame ----------------------------------------
        lw      $ra, 4($sp)           # restore caller return path
        addiu   $sp, $sp, 8           # restore 8-byte-aligned stack

        jr      $ra                   # tail back to caller
        nop                           # delay slot filler