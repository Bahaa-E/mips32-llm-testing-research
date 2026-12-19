probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    sw      $s1, 4($sp)
    sw      $s2, 0($sp)

    # ---- abs(x) in $s0 ----
    move    $s0, $a0
    bltz    $s0, p_neg_x
    nop
p_abs_x:
    # ---- abs(y) in $s1 ----
    move    $s1, $a1
    bltz    $s1, p_neg_y
    nop
p_abs_y:
    # ---- early exit when both zero ----
    bnez    $s0, p_loop
    nop
    bnez    $s1, p_loop
    nop
    li      $v0, 0
    j       p_ret
    nop

    # ---- Euclidean GCD loop ----
p_loop:
    bltu    $s0, $s1, p_swap
    nop
    subu    $s0, $s0, $s1
    bnez    $s0, p_loop
    nop
    move    $v0, $s1
    j       p_ret
    nop

p_swap:
    move    $s2, $s0
    move    $s0, $s1
    move    $s1, $s2
    j       p_loop
    nop

    # ---- abs helpers ----
p_neg_x:
    subu    $s0, $zero, $s0
    j       p_abs_x
    nop

p_neg_y:
    subu    $s1, $zero, $s1
    j       p_abs_y
    nop

    # ---- restore and return ----
p_ret:
    lw      $s2, 0($sp)
    lw      $s1, 4($sp)
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop