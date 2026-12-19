# ---------------------------------------------------------------------------
# probe: signed 32-bit clamp of x into the inclusive range [lo, hi]
#
#   in :  $a0 = x      (32-bit word, signed)
#         $a1 = lo     (32-bit word, signed)
#         $a2 = hi     (32-bit word, signed)   precondition: lo <= hi
#   out:  $v0 = lo <= result <= hi  (low 32 bits of the clamped value)
#
#   clobbers only caller-saved state ($a0-$a3, $t0-$t9, $v0-$v1, $at).
#   $s0-$s7, $fp, $gp are never written; $sp is restored to its entry value
#   (8-byte aligned) and control returns through the saved $ra.
# ---------------------------------------------------------------------------
probe:
        # ---- prologue: 8-byte-aligned frame, save caller return path -------
        addiu   $sp, $sp, -16                # 16 bytes => $sp stays 8B aligned
        sw      $ra, 12($sp)                 # caller return path
        sw      $s0, 8($sp)                  # callee-saved slot (kept intact)

        # ---- clamp --------------------------------------------------------
        move    $v0, $a0                     # candidate = x
        blt     $v0, $a1, p_probe_lo         # x <  lo  ->  result = lo
        nop
        bgt     $v0, $a2, p_probe_hi         # x >  hi  ->  result = hi
        nop
        j       p_probe_end                  # lo <= x <= hi : x already fits
        nop

p_probe_lo:
        move    $v0, $a1                     # below range: return lo
        j       p_probe_end
        nop

p_probe_hi:
        move    $v0, $a2                     # above range: return hi

p_probe_end:
        # ---- epilogue: restore callee-saved slot, $sp, and return ----------
        lw      $s0, 8($sp)
        lw      $ra, 12($sp)
        addiu   $sp, $sp, 16                 # $sp back to 8-byte-aligned entry
        jr      $ra
        nop