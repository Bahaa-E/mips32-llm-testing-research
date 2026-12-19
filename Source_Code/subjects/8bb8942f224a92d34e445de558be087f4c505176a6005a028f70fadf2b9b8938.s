probe:
    addi    $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    move    $s0, $a0
    move    $s1, $a1
    move    $s2, $a2
    slt     $t0, $s0, $s1
    move    $a0, $s1
    movn    $a0, $s0, $t0
    slt     $t0, $s0, $s2
    movn    $a0, $s2, $t0
    slt     $t0, $s1, $s2
    move    $a1, $s2
    movn    $a1, $s1, $t0
    slt     $t0, $s1, $s0
    movn    $a1, $s0, $t0
    slt     $t0, $s2, $s0
    movn    $a1, $s0, $t0
    sub     $v0, $a1, $a0
    jr      $ra
    nop