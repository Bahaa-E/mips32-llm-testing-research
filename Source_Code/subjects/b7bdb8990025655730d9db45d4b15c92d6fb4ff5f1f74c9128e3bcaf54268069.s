probe:
    # ---------- min / max of $a0 and $a1 ----------
    slt   $t0, $a0, $a1              # t0 = 1 if a0 < a1 (signed)
    move  $t1, $a0                   # t1 = a0  (tentative min)
    move  $t2, $a1                   # t2 = a1  (tentative max)
    bne   $t0, $zero, p_ab_ok        # already ordered: a0 < a1
    nop
    move  $t1, $a1                   # else swap -> t1 = min(a0,a1)
    move  $t2, $a0                   #               t2 = max(a0,a1)
p_ab_ok:
    # ---------- min of ( max(a0,a1) , a2 ) ----------
    slt   $t3, $t2, $a2              # t3 = 1 if t2 < a2 (signed)
    move  $t4, $t2                   # t4 = t2  (tentative min)
    move  $t5, $a2                   # t5 = a2  (tentative max)
    bne   $t3, $zero, p_c_ok         # already ordered: t2 < a2
    nop
    move  $t4, $a2                   # else swap -> t4 = min(t2,a2)
    move  $t5, $t2                   #               t5 = max(t2,a2)
p_c_ok:
    # ---------- median = max( min(a0,a1) , min(max(a0,a1),a2) ) ----------
    slt   $t6, $t1, $t4              # t6 = 1 if t1 < t4 (signed)
    move  $v0, $t1                   # v0 = t1  (tentative result)
    beq   $t6, $zero, p_ret          # t1 >= t4 -> keep t1
    nop
    move  $v0, $t4                   # else result = t4
p_ret:
    jr    $ra                        # $sp, $s0-$s7, $fp, $gp never touched
    nop