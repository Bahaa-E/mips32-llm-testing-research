probe:
    subu  $v0, $a0, $a1       # unsigned difference (wraps correctly)
    bne   $v0, $zero, p_check
    nop
    li    $v0, 0              # x == y
    j     p_ret
    nop
p_check:
    bltz  $v0, p_neg          # borrow occurred → x < y unsigned
    nop
    li    $v0, 1              # x > y unsigned
    j     p_ret
    nop
p_neg:
    li    $v0, -1             # x < y unsigned
p_ret:
    jr    $ra
    nop