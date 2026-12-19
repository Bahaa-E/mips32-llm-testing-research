probe:
    subu    $sp, $sp, 20
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)
    sw      $s3, 0($sp)
    move    $s0, $a0
    move    $s1, $a1
    sra     $t0, $s0, 31
    xor     $s0, $s0, $t0
    subu    $s0, $s0, $t0
    sra     $t0, $s1, 31
    xor     $s1, $s1, $t0
    subu    $s1, $s1, $t0
    beq     $s0, $zero, p_chk_y
    nop
    beq     $s1, $zero, p_ret_x
    nop
    move    $s2, $s0
    move    $s3, $s1
p_loop:
    beq     $s3, $zero, p_ret_s2
    nop
    divu    $s2, $s3
    mflo    $t0
    mfhi    $t1
    move    $s2, $s3
    move    $s3, $t1
    j       p_loop
    nop
p_ret_s2:
    move    $v0, $s2
    j       p_epilogue
    nop
p_ret_x:
    move    $v0, $s0
    j       p_epilogue
    nop
p_chk_y:
    move    $v0, $s1
p_epilogue:
    lw      $ra, 16($sp)
    lw      $s0, 12($sp)
    lw      $s1, 8($sp)
    lw      $s2, 4($sp)
    lw      $s3, 0($sp)
    addu    $sp, $sp, 20
    jr      $ra
    nop