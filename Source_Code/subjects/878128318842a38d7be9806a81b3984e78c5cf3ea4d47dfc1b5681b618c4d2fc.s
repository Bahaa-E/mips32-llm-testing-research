probe:
    li  $v0, 1
    ble $a1, $zero, p_ret
    nop
    li  $t0, 0
    sll $t0, $t0, 2
    add $t1, $a0, $t0
    lw  $t2, 0($t1)
    li  $t0, 1
p_loop:
    beq $t0, $a1, p_ret
    nop
    sll $t3, $t0, 2
    add $t1, $a0, $t3
    lw  $t4, 0($t1)
    ble $t2, $t4, p_next
    nop
    li  $v0, 0
    j   p_ret
    nop
p_next:
    move $t2, $t4
    addi $t0, $t0, 1
    j    p_loop
    nop
p_ret:
    jr   $ra
    nop