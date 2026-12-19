probe:
    li   $v0, 1
    li   $t0, 1
p_loop:
    sll  $t1, $t0, 1
    ble  $a0, $t1, p_done
    nop
    sll  $t0, $t0, 1
    j    p_loop
    nop
p_done:
    move $v0, $t0
    jr   $ra
    nop