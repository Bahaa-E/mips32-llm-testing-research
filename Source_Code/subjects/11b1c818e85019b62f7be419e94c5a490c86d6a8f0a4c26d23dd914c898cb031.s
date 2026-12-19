probe:
    addiu   $sp, $sp, -8
    nop
    sw      $ra, 4($sp)
    nop
    jal     p_signext
    nop
    move    $v0, $v0
    nop
    lw      $ra, 4($sp)
    nop
    addiu   $sp, $sp, 8
    nop
    jr      $ra
    nop

p_signext:
    li      $t0, 0xFFF
    nop
    and     $t0, $a0, $t0
    nop
    li      $t1, 0x800
    nop
    blez    $t0, p_se_done
    nop
    or      $t0, $t0, 0xFFFFF000
    nop
p_se_done:
    move    $v0, $t0
    nop
    jr      $ra
    nop