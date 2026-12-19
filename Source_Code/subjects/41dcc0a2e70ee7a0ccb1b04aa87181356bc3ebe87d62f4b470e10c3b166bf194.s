probe:
# ------------------------------------------------------------------
# probe : unsigned absolute difference of signed x ($a0) and y ($a1)
#         result = |x - y| computed exactly (64-bit magnitude),
#         low 32 result bits returned in $v0.
#
# Only caller-saved temporaries ($t0-$t4) are used, so $s0-$s7,
# $fp and $gp are never touched.  A single 8-byte frame is opened
# and closed so $sp stays doubleword aligned and $ra is restored.
# ------------------------------------------------------------------

    subu    $sp, $sp, 8              # open 8-byte frame ($sp stays 8-byte aligned)
    sw      $ra, 4($sp)              # save caller return path

    sra     $t0, $a0, 31             # xh = sign extension (high word) of x
    sra     $t1, $a1, 31             # yh = sign extension (high word) of y
    subu    $t2, $a0, $a1            # lo = xl - yl   (mod 2^32)
    sltu    $t3, $a0, $a1            # borrow = 1 if xl <u yl
    subu    $t4, $t0, $t1            # xh - yh
    subu    $t4, $t4, $t3            # hi = xh - yh - borrow  (true 64-bit high word)

    bgez    $t4, p_nonneg            # hi >= 0  <=>  (x - y) >= 0 as signed 64-bit
    nop
    subu    $v0, $zero, $t2          # negative branch: $v0 = -lo (low 32 bits)
    j       p_store
    nop

p_nonneg:
    move    $v0, $t2                 # non-negative branch: $v0 = lo

p_store:
    lw      $ra, 4($sp)              # restore caller return path
    addiu   $sp, $sp, 8              # restore 8-byte-aligned stack
    jr      $ra
    nop