probe:
# -------------------------------------------------------------------------
# probe - signed median of three 32-bit words
#   in :  $a0, $a1, $a2   (32-bit words, signed compare)
#   out:  $v0             (low 32 result bits)
#   uses only $t0-$t7 (caller-saved)
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the 8-byte
#   aligned stack and the caller return path are left intact.
# -------------------------------------------------------------------------

        move    $t0, $a0                 # t0 = a0
        move    $t1, $a1                 # t1 = a1
        slt     $t2, $t0, $t1            # t2 = 1 when a0 < a1 (signed)

        # ---- order the first pair: t3 = min(a0,a1), t4 = max(a0,a1) ----
        move    $t3, $t1                 # tentative min = a1
        move    $t4, $t1                 # tentative max = a1
        beq     $t2, $zero, p_swap       # a0 >= a1 -> swap the roles
        nop
        move    $t3, $a0                 # a0 < a1 : min = a0, max stays a1
        j       p_pair_done
        nop
p_swap:
        move    $t3, $a1                 # min = a1
        move    $t4, $a0                 # max = a0
p_pair_done:

        # ---- middle value: t6 = min(max(a0,a1), a2) ----
        slt     $t5, $t4, $a2            # t5 = 1 when max < a2 (signed)
        move    $t6, $a2                 # tentative middle = a2
        bne     $t5, $zero, p_mid_done   # max < a2 -> middle = max
        nop
        move    $t6, $t4                 # otherwise middle = max
p_mid_done:

        # ---- result: v0 = max(min(a0,a1), middle) ----
        slt     $t7, $t3, $t6            # t7 = 1 when min < middle (signed)
        move    $v0, $t3                 # tentative result = min
        beq     $t7, $zero, p_ret        # min >= middle -> result = min
        nop
        move    $v0, $t6                 # otherwise result = middle

p_ret:
        jr      $ra                      # return to caller, $ra untouched
        nop