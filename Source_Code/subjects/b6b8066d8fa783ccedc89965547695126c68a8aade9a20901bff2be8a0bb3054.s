# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#   in :  $a0 = x ,  $a1 = y          (32-bit words)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of that sum (0 or 1)
#   clobbers: $v0, $v1, $a0, $a1, $t0 (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
# ---------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8           # open 8-byte frame (keeps $sp aligned)
        sw      $ra, 4($sp)            # save caller return path
        sw      $fp, 0($sp)            # save incoming frame pointer
        addu    $fp, $sp, $zero        # $fp = $sp

        # ---- core computation ---------------------------------
        addu    $v0, $a0, $a1          # low 32 result bits (wrap allowed)
        sltu    $v1, $v0, $a0          # carry out = 1 iff unsigned sum wrapped
                                       # (result < $a0 means overflow past 2^32-1)
        # ---- epilogue -----------------------------------------
        addu    $sp, $fp, $zero        # $sp = $fp (frame still intact)
        lw      $fp, 0($sp)            # restore frame pointer
        lw      $ra, 4($sp)            # restore return address
        addiu   $sp, $sp, 8            # pop frame, $sp back to entry value
        jr      $ra                    # tail back to caller
        nop                            # explicit delay-slot filler