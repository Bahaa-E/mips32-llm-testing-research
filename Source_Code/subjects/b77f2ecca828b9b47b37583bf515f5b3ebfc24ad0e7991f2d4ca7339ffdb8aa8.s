probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    sw      $s4, 0($sp)

    li      $s0, 0          # best run length
    li      $s1, 0          # current run length
    li      $s2, 0          # index i
    li      $s3, 0          # previous value

    b       p_test
    nop

p_loop:
    sll     $t0, $s2, 2
    add     $t1, $a0, $t0
    lw      $t2, 0($t1)     # current element

    beq     $t2, $s3, p_same
    nop

    # Different from previous: reset current run
    li      $s1, 1
    b       p_check
    nop

p_same:
    addiu   $s1, $s1, 1

p_check:
    # Update best if current > best
    ble     $s1, $s0, p_next
    nop
    move    $s0, $s1

p_next:
    move    $s3, $t2
    addiu   $s2, $s2, 1

p_test:
    blt     $a1, $s2, p_done
    nop
    b       p_loop
    nop

p_done:
    move    $v0, $s0

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    lw      $s4, 0($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop