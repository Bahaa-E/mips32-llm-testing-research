probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    li      $s0, 0
    li      $s1, 0

p_loop:
    sll     $t0, $s0, 4
    add     $t0, $t0, $a0
    lw      $t1, 0($t0)
    andi    $t2, $t1, 0xFFF
    sll     $t2, $t2, 20
    sra     $t2, $t2, 20
    add     $s1, $s1, $t2
    addiu   $s0, $s0, 1
    li      $t3, 256
    blt     $s0, $t3, p_loop
    nop

    sll     $v0, $s1, 2
    srl     $v0, $v0, 2

p_done:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop