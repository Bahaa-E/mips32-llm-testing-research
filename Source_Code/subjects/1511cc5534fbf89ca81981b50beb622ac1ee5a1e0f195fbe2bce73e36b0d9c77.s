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
    li      $s2, 0          # previous sign: 0=zero/none, 1=positive, -1=negative
    li      $s3, 0          # current sign

    # Guard: if length < 2, return 0
    li      $t0, 2
    blt     $a1, $t0, p_done
    nop

p_loop:
    # Load array[i]
    sll     $t1, $s1, 2
    add     $t2, $a0, $t1
    lw      $t3, 0($t2)

    # Determine sign of current element
    li      $s3, 0
    bgtz    $t3, p_pos
    nop
    bltz    $t3, p_neg
    nop
    j       p_sign_done
    nop

p_pos:
    li      $s3, 1
    j       p_sign_done
    nop

p_neg:
    li      $s3, -1
    nop

p_sign_done:
    # If current element is zero, reset previous sign to 0 and advance
    beq     $s3, $zero, p_advance
    nop

    # If previous sign is zero (no prior non-zero), just update and advance
    beq     $s2, $zero, p_update_prev
    nop

    # Check if previous and current signs are strictly opposite
    # opposite means: (prev=1 and cur=-1) or (prev=-1 and cur=1)
    li      $t4, 1
    beq     $s2, $t4, p_check_neg
    nop
    li      $t4, -1
    bne     $s2, $t4, p_update_prev
    nop
    # prev is -1, cur must be 1 (since cur != 0 and we're here)
    addi    $s0, $s0, 1
    j       p_update_prev
    nop

p_check_neg:
    # prev is 1, check if cur is -1
    li      $t4, -1
    bne     $s3, $t4, p_update_prev
    nop
    addi    $s0, $s0, 1
    j       p_update_prev
    nop

p_advance:
    # Move current sign to previous
    move    $s2, $s3

p_update_prev:
    # Move current sign to previous
    move    $s2, $s3

    # Increment index
    addi    $s1, $s1, 1

    # Compare with length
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