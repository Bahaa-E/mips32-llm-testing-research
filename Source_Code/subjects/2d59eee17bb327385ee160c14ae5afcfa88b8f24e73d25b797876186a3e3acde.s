probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_sign_extend
    nop
    move    $a0, $v0
    jal     p_extract_low12
    nop
    move    $v0, $v1
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_sign_extend:
    sll     $v0, $a0, 20
    nop
    sra     $v0, $v0, 20
    jr      $ra
    nop

p_extract_low12:
    li      $v1, 0xFFF
    and     $v1, $a0, $v1
    jr      $ra
    nop