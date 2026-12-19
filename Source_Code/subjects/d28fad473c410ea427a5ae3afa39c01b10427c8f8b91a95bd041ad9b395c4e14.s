probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    beqz    $a1, p_.ret_zero
    nop
    li      $v0, 0
    li      $t0, 0

p_.loop:
    addiu   $t1, $t0, 1
    ge      $t1, $a1, p_.done
    nop
    sll     $t2, $t0, 2
    add     $t2, $t2, $a0
    lw      $t3, 0($t2)
    sll     $t4, $t1, 2
    add     $t4, $t4, $a0
    lw      $t5, 0($t4)
    beqz    $t3, p_.next
    nop
    beqz    $t5, p_.next
    nop
    sltz    $t3, $t6
    sltz    $t5, $t7
    bne     $t6, $t7, p_.count
    nop

p_.next:
    move    $t0, $t1
    j       p_.loop
    nop

p_.count:
    addiu   $v0, $v0, 1
    move    $t0, $t1
    j       p_.loop
    nop

p_.done:
    j       p_.ret
    nop

p_.ret_zero:
    li      $v0, 0

p_.ret:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop