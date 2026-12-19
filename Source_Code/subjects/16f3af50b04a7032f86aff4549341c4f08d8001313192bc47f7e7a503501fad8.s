probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    li      $s0, 0
    li      $s1, 0
    li      $s2, 0
    beq     $a1, $zero, p_done
    nop
p_loop:
    sll     $t0, $s0, 2
    add     $t1, $a0, $t0
    lw      $a0, 0($t1)
    addi    $a1, $s0, 1
    jal     lowmul
    nop
    add     $s2, $s2, $v0
    addiu   $s0, $s0, 1
    addiu   $s1, $s1, 1
    bne     $s1, $a1, p_loop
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