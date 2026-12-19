probe:
    move    $v0, $a0
    slt     $t0, $v0, $a1
    beq     $t0, $zero, p_hi
    nop
    move    $v0, $a1
    j       p_ret
    nop
p_hi:
    slt     $t0, $v0, $a2
    beq     $t0, $zero, p_ret
    nop
    move    $v0, $a2
p_ret:
    jr      $ra
    nop