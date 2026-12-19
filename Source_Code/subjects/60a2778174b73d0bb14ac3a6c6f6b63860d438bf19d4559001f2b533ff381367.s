probe:
    subu  $v0, $a0, $a1
    bltz  $v0, p_neg
    nop
    jr    $ra
    nop
p_neg:
    sub   $v0, $zero, $v0
    jr    $ra
    nop