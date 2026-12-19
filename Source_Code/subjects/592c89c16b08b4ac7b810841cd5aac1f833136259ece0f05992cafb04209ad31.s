probe:
    subu  $t0, $a0, $a1
    bltz  $t0, p_.neg
    nop
    move  $v0, $t0
    jr    $ra
    nop
p_.neg:
    subu  $v0, $zero, $t0
    jr    $ra
    nop