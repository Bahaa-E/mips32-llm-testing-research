probe:
    bnez    $a1, p_rot
    nop
    move    $v0, $a0
    jr      $ra
    nop

p_rot:
    addi    $t0, $zero, 32
    sub     $t1, $t0, $a1
    sllv    $t2, $a0, $a1
    srlv    $t3, $a0, $t1
    or      $v0, $t2, $t3
    jr      $ra
    nop