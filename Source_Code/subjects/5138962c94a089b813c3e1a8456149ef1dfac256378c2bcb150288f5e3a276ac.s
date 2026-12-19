probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_probe_impl
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_probe_impl:
    # Detect overflow: same signs but different result sign
    li      $t0, 0x80000000
    and     $t1, $a0, $t0
    and     $t2, $a1, $t0
    xor     $t3, $t1, $t2          # t3 bit31 = 1 iff signs differ
    addu    $t4, $a0, $a1
    and     $t5, $t4, $t0
    xor     $t6, $t3, $t5          # t6 bit31 = 1 iff overflow
    bne     $t6, $zero, p_sat
    nop
    move    $v0, $t4
    jr      $ra
    nop

p_sat:
    srl     $t7, $t3, 31           # t7 = 1 if original operands had different signs
    bne     $t7, $zero, p_ret_zero
    nop
    # Same-sign operands overflowed: saturate to max or min
    srl     $t8, $t1, 31           # t8 = 1 if operands were negative
    li      $v0, 0x7FFFFFFF
    beq     $t8, $zero, p_ret
    nop
    li      $v0, 0x80000000
    jr      $ra
    nop

p_ret_zero:
    li      $v0, 0
    jr      $ra
    nop