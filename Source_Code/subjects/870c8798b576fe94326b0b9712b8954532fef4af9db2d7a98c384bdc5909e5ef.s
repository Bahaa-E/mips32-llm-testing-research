probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    move    $s0, $a0
    move    $s1, $a1
    li      $s2, 0
    li      $s3, 0
    li      $t0, 0
    li      $t1, 0
p_loop:
    beq     $t0, $s1, p_done
    nop
    sll     $t2, $t0, 2
    add     $t3, $s0, $t2
    lw      $t4, 0($t3)
    add     $t5, $s3, $t4
    blez    $t5, p_reset
    nop
    move    $s3, $t5
    b       p_check
    nop
p_reset:
    li      $s3, 0
p_check:
    blez    $s3, p_next
    nop
    ble     $s3, $s2, p_next
    nop
    move    $s2, $s3
p_next:
    addiu   $t0, $t0, 1
    b       p_loop
    nop
p_done:
    move    $v0, $s2
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop