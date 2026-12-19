probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_floor_half
    nop
    j       $ra
    nop

p_floor_half:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    sll     $t0, $a0, 1
    sra     $t0, $t0, 1
    sll     $t1, $a1, 1
    sra     $t1, $t1, 1
    add     $t0, $t0, $t1
    sra     $t0, $t0, 1
    add     $t2, $t0, $t0
    slt     $t3, $t0, $zero
    sub     $t2, $a0, $t2
    sub     $t2, $t2, $a1
    sra     $t2, $t2, 1
    add     $t2, $t2, $t0
    move    $v0, $t2
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop