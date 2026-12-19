probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    beq     $a1, $zero, p_.ret_zero
    nop
    li      $v0, 0
    li      $t0, 0
p_.loop:
    sll     $t1, $t0, 2
    add     $t1, $t1, $a0
    lw      $t2, 0($t1)
    add     $v0, $v0, $t2
    addiu   $t0, $t0, 1
    bne     $t0, $a1, p_.loop
    nop
p_.ret:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop
p_.ret_zero:
    li      $v0, 0
    j       p_.ret
    nop