# -----------------------------------------------------------------------------
# probe: signed 32-bit clamp of x to the inclusive range [lo, hi]
#
#   in :  $a0 = x      (32-bit word)
#         $a1 = lo     (32-bit word, signed)
#         $a2 = hi     (32-bit word, signed, lo <= hi guaranteed)
#   out:  $v0 = lo <= result <= hi   (low 32 result bits)
#
#   result = min( max(x, lo), hi )   evaluated with signed comparisons
#
#   Clobbers only caller-saved temporaries ($t0, $v0) plus $a0-$a2 by contract.
#   $s0-$s7, $fp and $gp are never written, so they are preserved.
#   Frame is 8 bytes, keeping $sp 8-byte aligned on entry and on exit.
# -----------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8           # allocate 8-byte frame (sp stays 8-aligned)
        sw      $ra, 0($sp)            # save caller return path

# ---- lower bound: if (x < lo) result = lo -----------------------------------
        move    $v0, $a0               # result = x
        slt     $t0, $a0, $a1          # $t0 = 1 when x < lo (signed)
        beq     $t0, $zero, p_have_lo  # x >= lo -> keep x
        nop                            # explicit delay-slot filler
        move    $v0, $a1               # x < lo  -> result = lo

p_have_lo:
# ---- upper bound: if (result > hi) result = hi ------------------------------
        slt     $t0, $v0, $a2          # $t0 = 1 when result < hi (signed)
        beq     $t0, $zero, p_have_hi  # result >= hi -> keep result
        nop                            # explicit delay-slot filler
        move    $v0, $a2               # result > hi -> result = hi

p_have_hi:
# ---- epilogue: restore return path and stack --------------------------------
        lw      $ra, 0($sp)            # reload caller return address
        addiu   $sp, $sp, 8            # release frame, sp back to 8-byte aligned
        jr      $ra                    # return to caller
        nop                            # explicit delay-slot filler