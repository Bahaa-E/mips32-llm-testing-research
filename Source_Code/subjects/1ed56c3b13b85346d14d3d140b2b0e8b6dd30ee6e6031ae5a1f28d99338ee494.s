probe:
# -------------------------------------------------------------------------
# probe - clamp a signed 32-bit word into the inclusive range [lo, hi]
#
#   in :  $a0 = x     (32-bit word)
#         $a1 = lo    (signed, guaranteed lo <= hi)
#         $a2 = hi    (signed)
#   out:  $v0 = low 32 result bits, with lo <= $v0 <= hi
#
#   clobbers only caller-saved state ($a0-$a2, $t0, $v0) plus the
#   explicitly saved/restored $s0-$s2 and $ra.
#   $s3-$s7, $fp and $gp are never touched, so they stay intact.
# -------------------------------------------------------------------------

        addiu   $sp, $sp, -16          # 16 is a multiple of 8 -> frame stays
                                       # 8-byte aligned on entry and exit
        sw      $ra,  12($sp)          # keep the caller return path
        sw      $s0,   8($sp)          # only $s0-$s2 are used below, so only
        sw      $s1,   4($sp)          # those three need save slots
        sw      $s2,   0($sp)

        move    $s0, $a0               # $s0 = x
        move    $s1, $a1               # $s1 = lo
        move    $s2, $a2               # $s2 = hi

        # ---- lower clamp:  x = (x < lo) ? lo : x   (signed compare) ----
        slt     $t0, $s0, $s1          # $t0 = 1 when x < lo
        beq     $t0, $zero, p_have_lo  # already >= lo, skip the fixup
        nop                            # explicit nop after the control transfer
        move    $s0, $s1               # x := lo

p_have_lo:
        # ---- upper clamp:  x = (x > hi) ? hi : x   (signed compare) ----
        slt     $t0, $s2, $s0          # $t0 = 1 when hi < x
        beq     $t0, $zero, p_have_hi  # already <= hi, skip the fixup
        nop                            # explicit nop after the control transfer
        move    $s0, $s2               # x := hi

p_have_hi:
        move    $v0, $s0               # low 32 result bits in $v0

        # ---- epilogue: restore everything the caller owns ----
        lw      $ra,  12($sp)
        lw      $s0,   8($sp)
        lw      $s1,   4($sp)
        lw      $s2,   0($sp)
        addiu   $sp, $sp, 16           # undo the frame; 8-byte alignment kept
        jr      $ra                    # return to the caller
        nop                            # explicit nop after the control transfer