# ---------------------------------------------------------------
# probe - signed median of three 32-bit words
#   in :  $a0, $a1, $a2   (32-bit words, signed compare)
#   out:  $v0             (low 32 result bits)
#   clobbers caller-saved only ($t0-$t3, $at, $v0, $v1)
#   preserves $s0-$s7, $fp, $gp, $ra, $sp (8-byte aligned)
# ---------------------------------------------------------------
probe:
    addiu   $sp, $sp, -8            # frame, keeps $sp 8-byte aligned
    sw      $ra, 0($sp)             # save caller return path

    move    $t0, $a0                # t0 <- a0
    move    $t1, $a1                # t1 <- a1
    move    $t2, $a2                # t2 <- a2

    # ---- step 1: make sure t0 <= t1 (signed) ----
    slt     $t3, $t0, $t1           # t3 = 1 when t0 < t1
    bne     $t3, $zero, p_ok01      # already ordered
    nop
    move    $t3, $t0                # swap t0 <-> t1
    move    $t0, $t1
    move    $t1, $t3
p_ok01:
    # ---- step 2: make sure t1 <= t2 (signed) ----
    slt     $t3, $t1, $t2           # t3 = 1 when t1 < t2
    bne     $t3, $zero, p_ok12      # already ordered
    nop
    move    $t3, $t1                # swap t1 <-> t2
    move    $t1, $t2
    move    $t2, $t3
p_ok12:
    # ---- step 3: re-check t0 <= t1 (signed) ----
    slt     $t3, $t0, $t1           # t3 = 1 when t0 < t1
    bne     $t3, $zero, p_ok02      # already ordered
    nop
    move    $t3, $t0                # swap t0 <-> t1
    move    $t0, $t1
    move    $t1, $t3
p_ok02:
    # now t0 <= t1 <= t2, so the middle value is the median
    move    $v0, $t1                # return median in $v0

    lw      $ra, 0($sp)             # restore caller return path
    addiu   $sp, $sp, 8             # restore 8-byte-aligned stack
    jr      $ra                     # back to caller
    nop                             # explicit delay-slot nop