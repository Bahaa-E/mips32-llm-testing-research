probe:
    li      $v0, 0
    li      $t0, 32
    move    $t1, $a0
p_probe_loop:
    andi    $t2, $t1, 1
    sll     $v0, $v0, 1
    or      $v0, $v0, $t2
    srl     $t1, $t1, 1
    addiu   $t0, $t0, -1
    bne     $t0, $zero, p_probe_loop
    nop
    jr      $ra
    nop