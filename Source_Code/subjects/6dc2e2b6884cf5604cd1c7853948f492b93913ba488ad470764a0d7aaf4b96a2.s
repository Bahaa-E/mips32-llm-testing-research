probe:
    addu  $v0, $a0, $a1
    sltu  $v1, $v0, $a0
    move  $v0, $v0
    move  $v1, $v1
    jr    $ra
    nop