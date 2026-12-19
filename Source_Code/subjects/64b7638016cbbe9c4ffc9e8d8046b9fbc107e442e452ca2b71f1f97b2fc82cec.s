probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_count
    nop
    move    $v0, $v1
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_count:
    li      $v1, 0
    li      $t0, 32
    sll     $t1, $a0, 24
    srl     $t1, $t1, 24
p_loop:
    beq     $t0, $zero, p_done
    nop
    andi    $t2, $t1, 1
    add     $v1, $v1, $t2
    srl     $t1, $t1, 1
    addiu   $t0, $t0, -1
    j       p_loop
    nop
p_done:
    jr      $ra
    nop