probe:
    subu    $sp, $sp, 4
    sw      $ra, 0($sp)
    move    $t0, $a0
    bgez    $t0, p_pos
    nop
    subu    $t0, $zero, $t0
p_pos:
    li      $t1, 1
    li      $t2, 0
p_loop:
    beq     $t0, $zero, p_done
    nop
    li      $t3, 10
    div     $t0, $t3
    mflo    $t0
    mfhi    $t4
    add     $t2, $t2, $t4
    mul     $t1, $t1, -1
p_loop:
    beq     $t0, $zero, p_done
    nop
    li      $t3, 10
    div     $t0, $t3
    mflo    $t0
    mfhi    $t4
    add     $t2, $t2, $t4
    mul     $t1, $t1, -1
    j       p_loop
    nop
p_done:
    move    $v0, $t2
    mul     $v0, $v0, $t1
    lw      $ra, 0($sp)
    addu    $sp, $sp, 4
    jr      $ra
    nop