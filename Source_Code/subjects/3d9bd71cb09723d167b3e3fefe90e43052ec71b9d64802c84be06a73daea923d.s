probe:
    push    $ra
    push    $s0
    push    $s1
    push    $s2
    push    $s3
    li      $s0, 0          # counter
    li      $s1, 0          # index i
    li      $s2, 0          # previous sign: 0=zero/none, 1=positive, -1=negative
    bge     $s1, $a1, p_done
    nop
p_loop:
    sll     $t0, $s1, 2
    add     $t0, $t0, $a0
    lw      $t1, 0($t0)     # load current element
    # Determine sign of current element
    li      $t2, 0          # cur_sign = 0 (zero)
    ble     $t1, $zero, p_check_neg
    nop
    li      $t2, 1          # cur_sign = 1 (positive)
    j       p_check_prev
    nop
p_check_neg:
    bge     $t1, $zero, p_check_prev
    nop
    li      $t2, -1         # cur_sign = -1 (negative)
p_check_prev:
    # Compare with previous sign
    beq     $t2, $zero, p_advance   # current is zero, no pair
    nop
    beq     $s2, $zero, p_advance   # no previous non-zero sign
    nop
    # Check if signs are strictly opposite
    bne     $t2, $s2, p_not_same_sign
    nop
    j       p_advance
    nop
p_not_same_sign:
    # Both non-zero and different signs => opposite
    addi    $s0, $s0, 1
p_advance:
    # Update previous sign to current sign
    move    $s2, $t2
    addi    $s1, $s1, 1
    blt     $s1, $a1, p_loop
    nop
p_done:
    move    $v0, $s0
    pop     $s3
    pop     $s2
    pop     $s1
    pop     $s0
    pop     $ra
    jr      $ra
    nop