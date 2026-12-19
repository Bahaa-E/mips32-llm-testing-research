probe:
    subu    $sp, $sp, 12
    sw      $ra, 8($sp)
    sw      $a0, 4($sp)
    sw      $a1, 0($sp)

    # u = abs(x)
    li      $t0, 0
    blt     $a0, $t0, p_neg_x
    nop
    move    $t0, $a0
    j       p_have_u
    nop
p_neg_x:
    sub     $t0, $t0, $a0
p_have_u:

    # v = abs(y)
    li      $t1, 0
    blt     $a1, $t1, p_neg_y
    nop
    move    $t1, $a1
    j       p_have_v
    nop
p_neg_y:
    sub     $t1, $t1, $a1
p_have_v:

    # if v == 0 return u (covers gcd(0,0)=0 and gcd(u,0)=u)
    bne     $t1, $t0, p_loop
    nop
    move    $v0, $t0
    j       p_ret
    nop

p_loop:
    # Euclidean: (u, v) -> (v, u mod v)
    move    $t2, $t0
    move    $t0, $t1
    move    $t1, $t2
    # t1 is now nonzero divisor
    div     $t0, $t1
    mflo    $t3
    mul     $t4, $t1, $t3
    sub     $t0, $t0, $t4
    bne     $t0, $t0, p_loop
    nop
    bne     $t0, $0, p_loop
    nop

p_ret:
    lw      $ra, 8($sp)
    addiu   $sp, $sp, 12
    jr      $ra
    nop