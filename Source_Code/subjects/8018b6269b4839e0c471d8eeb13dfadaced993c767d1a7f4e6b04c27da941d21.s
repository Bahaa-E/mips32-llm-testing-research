probe:
    beq  $a1, $zero, p_zero      # k == 0 -> result = x
    nop
    li   $t0, 32
    sub  $t1, $t0, $a1           # t1 = 32 - k
    sllv $v0, $a0, $a1           # v0 = x << k
    srlv $t2, $a0, $t1           # t2 = x >> (32 - k)
    or   $v0, $v0, $t2           # rotate-left combine
    j    p_done
    nop
p_zero:
    move $v0, $a0                # k == 0
p_done:
    jr   $ra
    nop