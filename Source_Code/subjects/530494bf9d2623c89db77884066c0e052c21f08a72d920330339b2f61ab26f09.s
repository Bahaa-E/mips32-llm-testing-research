probe:
# -------------------------------------------------------------------------
# probe : lexicographic signed comparison of two equal-length word arrays
#
#   in : $a0 = base address of array A (read-only)
#        $a1 = base address of array B (read-only)
#        $a2 = common element count (0 .. 16)
#   out: $v0 = -1 (A < B), 0 (A == B), +1 (A > B)   [low 32 bits]
#
#   Only caller-saved temporaries ($t0-$t5) are used, so $s0-$s7, $fp and
#   $gp are never disturbed.  The frame is 8 bytes wide, therefore $sp is
#   8-byte aligned on entry and on exit, and $ra is saved/restored so the
#   caller return path is intact.  Every branch/jump has an explicit nop
#   in its delay slot.
# -------------------------------------------------------------------------
        addiu   $sp, $sp, -8            # open 8-byte frame (alignment preserved)
        sw      $ra, 4($sp)             # save caller return path

        move    $t0, $a0                # $t0 = cursor into A
        move    $t1, $a1                # $t1 = cursor into B
        move    $t2, $a2                # $t2 = remaining element count
        li      $v0, 0                  # default verdict: arrays are equal

        beqz    $t2, p_probe_ret        # length 0 -> equal, never dereference
        nop

p_probe_loop:
        lw      $t3, 0($t0)             # signed word A[i]
        lw      $t4, 0($t1)             # signed word B[i]
        bne     $t3, $t4, p_probe_diff  # first differing element decides
        nop

        addiu   $t0, $t0, 4             # advance A cursor
        addiu   $t1, $t1, 4             # advance B cursor
        addiu   $t2, $t2, -1            # one fewer element left
        bnez    $t2, p_probe_loop       # keep scanning
        nop

p_probe_ret:                            # $v0 already holds the verdict
        lw      $ra, 4($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # close frame, $sp 8-byte aligned again
        jr      $ra
        nop

p_probe_diff:
        slt     $t5, $t3, $t4           # signed test: 1 when A[i] < B[i]
        beqz    $t5, p_probe_greater    # otherwise A[i] > B[i]
        nop
        li      $v0, -1                 # 0xFFFFFFFF = low 32 bits of -1
        j       p_probe_ret
        nop

p_probe_greater:
        li      $v0, 1                  # A[i] > B[i]
        j       p_probe_ret
        nop