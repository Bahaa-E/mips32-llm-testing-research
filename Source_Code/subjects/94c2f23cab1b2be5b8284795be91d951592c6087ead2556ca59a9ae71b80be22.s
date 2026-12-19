probe:
    addu  $v0, $a0, $a1              # v0 = a0 + a1 (no trap on overflow)
    bgez  $a0, p_check_a1_pos        # a0 >= 0?  check a1 next
    nop
    bgez  $a1, p_ret                 # a0 < 0, a1 >= 0 → mixed signs, no overflow
    nop
    bgez  $v0, p_underflow           # both negative, result ≥ 0 → underflow
    nop
    j     p_ret                      # both negative, result < 0 → no overflow
    nop

p_check_a1_pos:
    bgez  $a1, p_check_pos           # a1 >= 0 → both positive, check overflow
    nop
    j     p_ret                      # a1 < 0 → mixed signs, no overflow
    nop

p_check_pos:
    bgez  $v0, p_ret                 # both positive, result ≥ 0 → no overflow
    nop
    li    $v0, 0x7FFFFFFF            # positive overflow → clamp to INT_MAX
    j     p_ret
    nop

p_underflow:
    li    $v0, 0x80000000            # negative overflow → clamp to INT_MIN

p_ret:
    jr    $ra                        # return to caller
    nop