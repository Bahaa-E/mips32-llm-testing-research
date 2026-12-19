probe:
# ---------------------------------------------------------------------
# probe : clamp a signed 32-bit word into the inclusive interval
#         [lo, hi]   (precondition: lo <= hi in signed order)
#
#   in   : $a0 = x    (32-bit word)
#          $a1 = lo   (32-bit word)
#          $a2 = hi   (32-bit word)
#   out  : $v0 = low 32 bits of the clamped value
#
#   Register/stack discipline:
#     * $s0-$s7, $fp, $gp are never written, so they need no saving.
#     * $sp is used only for one 8-byte frame; it is restored exactly.
#     * $ra is stored in that frame and reloaded before the return,
#       so the caller return path is intact.
#     * The helper p_probe_clamp only touches caller-saved $t0/$t1/$v0.
#     * Every control transfer is followed by an explicit nop.
# ---------------------------------------------------------------------

        addiu   $sp, $sp, -8         # open an 8-byte frame ($sp stays aligned)
        sw      $ra, 0($sp)          # save the caller return path

        jal     p_probe_clamp        # $a0/$a1/$a2 already in place
        nop                          # explicit delay-slot nop

        lw      $ra, 0($sp)          # reload the caller return path
        addiu   $sp, $sp, 8          # close the frame, $sp back to entry value

        jr      $ra                  # return to caller
        nop                          # explicit delay-slot nop


# ---------------------------------------------------------------------
# p_probe_clamp : private helper
#   in  : $a0 = x, $a1 = lo, $a2 = hi   (signed words, lo <= hi)
#   out : $v0 = clamped value
#   clobbers only caller-saved $t0, $t1, $v0
# ---------------------------------------------------------------------
p_probe_clamp:
        move    $v0, $a0             # tentative result = x

        slt     $t0, $v0, $a1        # $t0 = 1  <=>  x < lo   (signed)
        beq     $t0, $zero, p_probe_have_lo
        nop                          # explicit delay-slot nop
        move    $v0, $a1             # below range -> lift up to lo

p_probe_have_lo:
        slt     $t1, $a2, $v0        # $t1 = 1  <=>  hi < result (signed)
        beq     $t1, $zero, p_probe_done
        nop                          # explicit delay-slot nop
        move    $v0, $a2             # above range -> pull down to hi

p_probe_done:
        jr      $ra                  # back to probe
        nop                          # explicit delay-slot nop