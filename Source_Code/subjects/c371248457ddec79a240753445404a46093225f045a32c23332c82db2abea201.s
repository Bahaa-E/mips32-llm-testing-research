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
p_skip_neg_x:
    # ---- abs(y) in $s1 ----
    move    $s1, $a1
    bltz    $s1, p_neg_y
    nop
p_skip_neg_y:
    # ---- both zero? ----
    or      $t0, $s0, $s1
    beqz    $t0, p_ret_zero
    nop

    # ---- binary GCD (Stein's algorithm) ----
    # common power-of-2 factor
    li      $s2, 0
p_count_shift:
    beqz    $s0, p_count_done
    nop
    andi    $t0, $s0, 1
    bnez    $t0, p_count_done
    nop
    srli    $s0, $s0, 1
    addiu   $s2, $s2, 1
    j       p_count_shift
    nop

p_count_done:
    # strip trailing zeros from y
p_strip_y:
    andi    $t0, $s1, 1
    bnez    $t0, p_strip_y_done
    nop
    srli    $s1, $s1, 1
    j       p_strip_y
    nop

p_strip_y_done:
    # main loop
p_loop:
    beqz    $s0, p_loop_end
    nop
    # make x even
p_make_x_even:
    andi    $t0, $s0, 1
    bnez    $t0, p_x_even
    nop
    srli    $s0, $s0, 1
    j       p_make_x_even
    nop

p_x_even:
    # compare x and y
    bltu    $s0, $s1, p_swap
    nop
    subu    $t1, $s0, $s1
    move    $s0, $t1
    j       p_loop
    nop

p_swap:
    move    $t1, $s0
    move    $s0, $s1
    move    $s1, $t1
    j       p_loop
    nop

p_loop_end:
    # result = y << shift
    sllv    $v0, $s1, $s2
    j       p_restore
    nop

p_ret_zero:
    li      $v0, 0

p_restore:
    lw      $s2, 0($sp)
    lw      $s1, 4($sp)
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop

p_neg_x:
    subu    $s0, $zero, $s0
    j       p_skip_neg_x
    nop

p_neg_y:
    subu    $s1, $zero, $s1
    j       p_skip_neg_y
    nop