# -----------------------------------------------------------------------
# probe - signed median of three 32-bit words
#   in :  $a0 = x , $a1 = y , $a2 = z
#   out:  $v0 = median(x, y, z)   (low 32 result bits)
#
# Clobbers only caller-saved temporaries ($t0-$t4).
# $s0-$s7, $fp, $gp are never written, $sp is never modified, so the
# 8-byte-aligned stack and the caller return path are left intact.
# Every control transfer carries an explicit nop in its delay slot.
# -----------------------------------------------------------------------

probe:
    move    $t0, $a0                 # t0 <- x   (working copy)
    move    $t1, $a1                 # t1 <- y
    move    $t2, $a2                 # t2 <- z

    # ---- pass 1: order (t0, t1) ------------------------------------
    slt     $t3, $t1, $t0            # t3 = 1 if t1 < t0 (signed)
    beq     $t3, $zero, p_s01_done   # already ordered -> skip swap
    nop
p_s01_swap:
    move    $t4, $t0                 # swap t0 <-> t1
    move    $t0, $t1
    move    $t1, $t4
p_s01_done:

    # ---- pass 2: order (t1, t2) ------------------------------------
    slt     $t3, $t2, $t1            # t3 = 1 if t2 < t1 (signed)
    beq     $t3, $zero, p_s12_done   # already ordered -> skip swap
    nop
p_s12_swap:
    move    $t4, $t1                 # swap t1 <-> t2
    move    $t1, $t2
    move    $t2, $t4
p_s12_done:

    # ---- pass 3: re-order (t0, t1) ---------------------------------
    slt     $t3, $t1, $t0            # t3 = 1 if t1 < t0 (signed)
    beq     $t3, $zero, p_s01b_done  # already ordered -> skip swap
    nop
p_s01b_swap:
    move    $t4, $t0                 # swap t0 <-> t1
    move    $t0, $t1
    move    $t1, $t4
p_s01b_done:

    # invariant: t0 <= t1 <= t2  (signed), so t1 is the median
    move    $v0, $t1                 # return low 32 bits of the median

    jr      $ra                      # caller return path
    nop                              # explicit delay-slot nop