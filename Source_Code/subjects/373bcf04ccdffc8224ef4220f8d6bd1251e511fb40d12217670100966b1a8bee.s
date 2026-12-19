probe:
    push    $ra
    push    $s0
    push    $s1
    push    $s2
    push    $s3
    li      $s0, 0          # count of opposite-sign adjacent pairs
    li      $s1, 0          # index i
    li      $s2, 2          # sentinel: neither positive nor negative
    ble     $a1, $zero, p_done
    li      $s3, 1
    sub     $s3, $a1, $s3   # last valid index = length - 1
    ble     $s3, $zero, p_done  # length <= 1, no pairs possible

p_loop:
    sll     $t0, $s1, 2
    add     $t0, $t0, $a0
    lw      $t1, 0($t0)     # arr[i]
    lw      $t2, 4($t0)     # arr[i+1]

    # classify t1: 0=zero, 1=positive, 2=negative
    li      $t3, 2
    move    $t4, $t3        # default: negative
    beq     $t1, $zero, p_c1z
    bgez    $t1, p_c1p
    j       p_c1done
p_c1z:
    li      $t4, 0
    j       p_c1done
p_c1p:
    li      $t4, 1
p_c1done:

    # classify t2: 0=zero, 1=positive, 2=negative
    move    $t5, $t3        # default: negative
    beq     $t2, $zero, p_c2z
    bgez    $t2, p_c2p
    j       p_c2done
p_c2z:
    li      $t5, 0
    j       p_c2done
p_c2p:
    li      $t5, 1
p_c2done:

    # increment count when signs are strictly opposite
    # (pos,neg) or (neg,pos)
    li      $t6, 1
    beq     $t4, $t6, p_chk_neg
    li      $t6, 2
    bne     $t4, $t6, p_next
p_chk_neg:
    li      $t6, 2
    beq     $t5, $t6, p_incr
    j       p_next
p_incr:
    addi    $s0, $s0, 1

p_next:
    addi    $s1, $s1, 1
    blt     $s1, $s3, p_loop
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