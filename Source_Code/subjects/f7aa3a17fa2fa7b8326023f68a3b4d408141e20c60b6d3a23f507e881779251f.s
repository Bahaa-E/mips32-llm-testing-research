probe:
    push    $ra
    push    $s0
    push    $s1
    push    $s2
    push    $s3
    li      $s0, 0          # count
    li      $s1, 0          # index i
    li      $s2, 0          # prev_sign: 0=zero, 1=positive, 2=negative
    bge     $a1, $zero, p_check_len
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

p_check_len:
    ble     $s1, $a1, p_loop
    nop
    b       p_done
    nop

p_loop:
    sll     $s3, $s1, 2
    addu    $s3, $a0, $s3
    lw      $s3, 0($s3)     # current element
    # Determine sign of current element
    li      $t0, 0          # cur_sign = 0 (zero)
    ble     $s3, $zero, p_check_pos
    nop
    li      $t0, 1          # cur_sign = 1 (positive)
    b       p_check_pair
    nop
p_check_pos:
    bge     $s3, $zero, p_check_pair
    nop
    li      $t0, 2          # cur_sign = 2 (negative)
p_check_pair:
    # If prev_sign is nonzero and cur_sign is nonzero and they differ, count
    beq     $s2, $zero, p_advance
    nop
    beq     $t0, $zero, p_advance
    nop
    bne     $s2, $t0, p_incr_count
    nop
    b       p_advance
    nop
p_incr_count:
    addiu   $s0, $s0, 1
p_advance:
    move    $s2, $t0        # prev_sign = cur_sign
    addiu   $s1, $s1, 1
    b       p_check_len
    nop