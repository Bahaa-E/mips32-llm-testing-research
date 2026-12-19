probe:
    li  $v0, 1
    li  $t0, 2
p_loop:
    sll $t1, $t0, 1
    bge $a0, $t1, p_next
    nop
    move $v0, $t0
    jr  $ra
    nop
p_next:
    move $t0, $t1
    j   p_loop
    nop