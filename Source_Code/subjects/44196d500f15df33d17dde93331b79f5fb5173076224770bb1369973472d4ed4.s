probe:
    li  $v0, 1
    li  $t0, 2
p_loop:
    sll $t1, $t0, 1
    ble $a0, $t1, p_done
    nop
    move  $t0, $t1
    nop
    j   p_loop
    nop
p_done:
    jr  $ra
    nop