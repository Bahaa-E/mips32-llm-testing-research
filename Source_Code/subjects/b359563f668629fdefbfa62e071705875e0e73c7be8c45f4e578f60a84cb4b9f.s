probe:
    push    $ra
    push    $s0
    push    $s1
    push    $s2
    push    $s3
    push    $s4
    push    $s5
    push    $s6
    push    $s7
    push    $fp
    push    $gp

    li      $s0, 0          # count
    li      $s1, 0          # index i
    li      $s2, 0          # prev_sign: 0=zero, 1=positive, 2=negative
    bge     $a1, $s1, p_loop
    nop
    j       p_done
    nop

p_loop:
    sll     $t0, $s1, 2
    add     $t0, $t0, $a0
    lw      $t1, 0($t0)     # load array[i]

    # Determine sign of current element
    li      $t2, 0          # cur_sign: 0=zero, 1=positive, 2=negative
    bltz    $t1, p_neg
    nop
    bgez    $t1, p_nonneg
    nop
p_neg:
    li      $t2, 2
    j       p_check
    nop
p_nonneg:
    beq     $t1, $0, p_zero
    nop
    li      $t2, 1
    j       p_check
    nop
p_zero:
    li      $t2, 0

p_check:
    # If prev_sign != 0 and cur_sign != 0 and prev_sign != cur_sign, count++
    beq     $s2, $0, p_advance
    nop
    beq     $t2, $0, p_advance
    nop
    beq     $s2, $t2, p_advance
    nop
    addiu   $s0, $s0, 1

p_advance:
    move    $s2, $t2
    addiu   $s1, $s1, 1
    blt     $s1, $a1, p_loop
    nop

p_done:
    move    $v0, $s0

    pop     $gp
    pop     $fp
    pop     $s7
    pop     $s6
    pop     $s5
    pop     $s4
    pop     $s3
    pop     $s2
    pop     $s1
    pop     $s0
    pop     $ra
    jr      $ra
    nop