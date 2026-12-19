probe:
    li   $t0, 0              # i = 0
    li   $t2, 0              # count = 0
    slti $t1, $a1, 2         # length < 2 ?
    bne  $t1, $zero, p_ret
    nop
    addi $t1, $a1, -1        # limit = length - 1
p_loop:
    sll  $t5, $t0, 2
    add  $t5, $a0, $t5
    lw   $t3, 0($t5)         # cur
    lw   $t4, 4($t5)         # nxt
    beq  $t3, $zero, p_next
    nop
    beq  $t4, $zero, p_next
    nop
    slt  $t6, $zero, $t3     # cur < 0 ?
    slt  $t7, $zero, $t4     # nxt < 0 ?
    beq  $t6, $t7, p_next
    nop
    addi $t2, $t2, 1
p_next:
    addi $t0, $t0, 1
    slt  $t5, $t0, $t1       # i < limit ?
    bne  $t5, $zero, p_loop
    nop
p_ret:
    move $v0, $t2
    jr   $ra
    nop