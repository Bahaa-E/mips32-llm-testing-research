probe:
    bltz $a0, p_neg0
    nop
    move $t0, $a0
    j    p_pos0
    nop
p_neg0:
    sub  $t0, $zero, $a0
p_pos0:
    bltz $a1, p_neg1
    nop
    move $t1, $a1
    j    p_pos1
    nop
p_neg1:
    sub  $t1, $zero, $a1
p_pos1:
    beq  $t1, $zero, p_out
    nop
p_loop:
    divu $t0, $t1
    mfhi $t2
    move $t0, $t1
    move $t1, $t2
    bne  $t1, $zero, p_loop
    nop
p_out:
    move $v0, $t0
    jr   $ra
    nop