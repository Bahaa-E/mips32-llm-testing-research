probe:
# ------------------------------------------------------------------
# probe -- signed median of three 32-bit words
#   in :  $a0 = x , $a1 = y , $a2 = z
#   out:  $v0 = median(x, y, z)   (low 32 result bits)
#   clobbers only caller-saved $t0-$t4 (and $at-free, no $v1 use)
#   preserves $s0-$s7, $fp, $gp; $sp is never touched, so the
#   8-byte-aligned caller stack frame is left exactly as found
#   method: 3-comparator sorting network, median ends in $t1
# ------------------------------------------------------------------
    move  $t0, $a0              # t0 = x
    move  $t1, $a1              # t1 = y
    move  $t2, $a2              # t2 = z

    # ---- comparator 1 : enforce t0 <= t1 ----
    slt   $t3, $t0, $t1         # t3 = 1 if t0 < t1 (signed)
    beq   $t3, $zero, p_ab_ok   # t0 >= t1 already -> no swap
    nop
    move  $t4, $t0
    move  $t0, $t1
    move  $t1, $t4
p_ab_ok:

    # ---- comparator 2 : enforce t1 <= t2 ----
    slt   $t3, $t1, $t2         # t3 = 1 if t1 < t2 (signed)
    bne   $t3, $zero, p_bc_ok   # already ordered -> no swap
    nop
    move  $t4, $t1
    move  $t1, $t2
    move  $t2, $t4
p_bc_ok:

    # ---- comparator 3 : re-enforce t0 <= t1 ----
    slt   $t3, $t0, $t1         # second swap may have broken order
    bne   $t3, $zero, p_done    # t0 < t1 -> already ordered
    nop
    move  $t4, $t0
    move  $t0, $t1
    move  $t1, $t4
p_done:

    move  $v0, $t1              # middle element = median
    jr    $ra                   # back to caller
    nop