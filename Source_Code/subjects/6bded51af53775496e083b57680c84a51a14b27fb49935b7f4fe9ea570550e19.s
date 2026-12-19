probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    li      $v0, 0
    li      $s0, 0
    li      $s1, 0
    move    $s2, $a0
    li      $s3, 0
p_loop:
    slt     $t0, $s3, $a1
    beq     $t0, $zero, p_done
    nop
    sll     $t1, $s3, 2
    add     $t2, $s2, $t1
    lw      $t3, 0($t2)
    add     $s0, $s0, $t3
    slt     $t4, $s0, $zero
    beq     $t4, $zero, p_keep
    nop
    move    $s0, $zero
p_keep:
    slt     $t5, $s1, $s0
    beq     $t5, $zero, p_next
    nop
    move    $s1, $s0
p_next:
    addiu   $s3, $s3, 1
    j       p_loop
    nop
p_done:
    move    $v0, $s1
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop