probe:
    sltu $t0, $a0, $a1          # $t0 = 1 if x < y (unsigned)
    sltu $t1, $a1, $a0          # $t1 = 1 if y < x (unsigned)

    beq  $t0, $zero, p_check_gt # x not less than y -> check greater
    nop

    li   $v0, -1                # x < y
    j    p_done
    nop

p_check_gt:
    bne  $t1, $zero, p_greater  # y < x -> x > y
    nop

    li   $v0, 0                 # x == y
    j    p_done
    nop

p_greater:
    li   $v0, 1                 # x > y

p_done:
    jr   $ra
    nop