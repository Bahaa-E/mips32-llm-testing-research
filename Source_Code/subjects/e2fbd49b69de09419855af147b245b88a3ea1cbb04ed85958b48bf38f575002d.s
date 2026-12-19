probe:
    addiu  $sp, $sp, -8
    sw     $ra, 4($sp)
    li     $v0, 0
    blez   $a2, p_.ret
    li     $t0, 0
p_.loop:
    sll    $t1, $t0, 2
    add    $t2, $a0, $t1
    add    $t3, $a1, $t1
    lw     $t4, 0($t2)
    lw     $t5, 0($t3)
    beq    $t4, $t5, p_.next
    blt    $t4, $t5, p_.neg
    li     $v0, 1
    j      p_.ret
    nop
p_.neg:
    li     $v0, -1
    j      p_.ret
    nop
p_.next:
    addiu  $t0, $t0, 1
    blt    $t0, $a2, p_.loop
    nop
p_.ret:
    lw     $ra, 4($sp)
    addiu  $sp, $sp, 8
    jr     $ra
    nop