# ------------------------------------------------------------------
# probe : clamp a signed 32-bit word into the inclusive range [lo,hi]
#
#   in :  $a0 = x        (32-bit word)
#         $a1 = lo       (32-bit word, lo <= hi in signed order)
#         $a2 = hi       (32-bit word)
#   out:  $v0 = low 32 result bits of clamp(x, lo, hi)
#
#   clobbers only caller-saved registers ($t0-$t2, $v0, $a0-$a2, $ra)
#   preserves $s0-$s7, $fp, $gp, keeps $sp 8-byte aligned,
#   returns through the saved $ra.
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8           # 8-byte aligned frame
        sw      $ra, 4($sp)            # save caller return path

        move    $t0, $a0               # x
        move    $t1, $a1               # lo
        move    $t2, $a2               # hi
        jal     p_clamp                # helper may use caller-saved regs
        nop                            # delay slot

        # result already in $v0

        lw      $ra, 4($sp)            # restore return path
        addiu   $sp, $sp, 8            # restore 8-byte aligned stack
        jr      $ra
        nop                            # delay slot


# ------------------------------------------------------------------
# p_clamp : helper.  in $t0 = x, $t1 = lo, $t2 = hi ; out $v0
#           signed comparisons, inclusive bounds, lo <= hi assumed.
# ------------------------------------------------------------------
p_clamp:
        move    $v0, $t0               # default: x is already in range
        blt     $t0, $t1, p_c_lo       # x < lo ?
        nop
        bgt     $t0, $t2, p_c_hi       # x > hi ?
        nop
        jr      $ra
        nop

p_c_lo:
        move    $v0, $t1               # clamp up to lo
        jr      $ra
        nop

p_c_hi:
        move    $v0, $t2               # clamp down to hi
        jr      $ra
        nop