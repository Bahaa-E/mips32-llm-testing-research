probe:
    subu    $sp, $sp, 4
    sw      $ra, 0($sp)
    move    $t0, $a0
    sra     $t1, $a0, 31
    xor     $t0, $t0, $t1
    subu    $t0, $t0, $t1
    li      $t2, 1
    li      $t3, 0
    li      $t4, 0
p_loop:
    beq     $t0, $zero, p_done
    nop
    li      $t5, 10
    div     $t0, $t5
    mflo    $t0
    mfhi    $t6
    add     $t3, $t3, $t6
    beq     $t2, $zero, p_sub
    nop
    add     $t4, $t4, $t6
    j       p_next
    nop
p_sub:
    sub     $t4, $t4, $t6
p_next:
    xori    $t2, $t2, 1
    j       p_loop
    nop
p_done:
    move    $v0, $t4
    lw      $ra, 0($sp)
    addiu   $sp, $sp, 4
    jr      $ra
    nop