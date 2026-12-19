probe:
    addiu   $sp, $sp, -8
    nop
    sw      $ra, 4($sp)
    nop
    jal     p_signext
    nop
    move    $s0, $v0
    nop
    sll     $a0, $s0, 16
    nop
    srl     $a0, $a0, 16
    nop
    move    $v0, $a0
    nop
    lw      $ra, 4($sp)
    nop
    addiu   $sp, $sp, 8
    nop
    jr      $ra
    nop

p_signext:
    sll     $v0, $a0, 20
    nop
    sra     $v0, $v0, 20
    nop
    jr      $ra
    nop