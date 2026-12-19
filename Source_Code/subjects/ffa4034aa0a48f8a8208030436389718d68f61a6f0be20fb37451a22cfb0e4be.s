probe:
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    li      $v0, 0          # Initialize max_diff = 0
    li      $s0, 0          # i = 0
    
p_outer:
    sub     $t0, $a1, 1     # i < length - 1
    bge     $s0, $t0, p_done
    nop

    sll     $t1, $s0, 2     # offset = i * 4
    addu    $t1, $t1, $a0
    lw      $s1, 0($t1)     # s1 = a[i]

    addi    $s2, $s0, 1     # j = i + 1

p_inner:
    bge     $s2, $a1, p_next_i
    nop

    sll     $t2, $s2, 2     # offset = j * 4
    addu    $t2, $t2, $a0
    lw      $s3, 0($t2)     # s3 = a[j]

    sub     $s4, $s1, $s3   # diff = a[i] - a[j]

    ble     $s4, $v0, p_skip
    nop
    move    $v0, $s4        # max_diff = diff

p_skip:
    addi    $s2, $s2, 1
    j       p_inner
    nop

p_next_i:
    addi    $s0, $s0, 1
    j       p_outer
    nop

p_done:
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop