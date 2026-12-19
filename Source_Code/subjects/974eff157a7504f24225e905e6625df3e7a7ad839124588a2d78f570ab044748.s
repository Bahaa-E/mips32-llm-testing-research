probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    li      $s0, 0
    li      $s1, 0

p_loop:
    sll     $t0, $s0, 4
    add     $t1, $a0, $t0
    lw      $t2, 0($t1)
    andi    $t3, $t2, 0xFFF
    sll     $t3, $t3, 20
    sra     $t3, $t3, 20
    add     $s1, $s1, $t3
    addiu   $s0, $s0, 1
    li      $t4, 256
    blt     $s0, $t4, p_loop
    nop

    sll     $v0, $s1, 2
    srav    $v0, $v0, $s1

p_done:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop