probe:
    add   $t0, $a0, $a1          # $t0 = a0 + a1 (mod 2^32)
    bltz  $a0, p_neg_side        # if a0 < 0, positive overflow impossible
    bltz  $a1, p_neg_side        # if a1 < 0, positive overflow impossible
    bgez  $t0, p_done            # both nonneg, sum nonneg: no overflow
    li    $v0, 0x7FFFFFFF        # positive saturation
    jr    $ra
    nop
p_neg_side:
    bgez  $a0, p_done            # a0 >= 0: negative overflow impossible
    bgez  $a1, p_done            # a1 >= 0: negative overflow impossible
    bgez  $t0, p_done            # both negative, sum nonneg: no overflow
    lui   $v0, 0x8000            # negative saturation: 0x80000000
    jr    $ra
    nop
p_done:
    move  $v0, $t0               # no overflow: plain result
    jr    $ra
    nop