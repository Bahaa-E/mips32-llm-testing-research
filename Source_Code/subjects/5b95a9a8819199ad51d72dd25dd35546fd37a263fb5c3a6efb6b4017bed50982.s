probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    li      $s0, 0
    li      $s1, 0

p_loop:
    sll     $t0, $s0, 16
    srl     $t0, $t0, 20
    sll     $t1, $a0, 16
    srl     $t1, $t1, 20
    addu    $t2, $t0, $t1
    sra     $t3, $t2, 31
    add     $t2, $t2, $t3
    sra     $t2, $t2, 1
    li      $t4, 1
    sllv    $t4, $t4, $t2
    and     $t5, $a0, $t4
    srl     $t5, $t5, $t2
    li      $t6, 1
    sllv    $t6, $t6, $s0
    xor     $s1, $s1, $t6
    beq     $t5, $zero, p_next
    nop
    xor     $s1, $s1, $t4
p_next:
    addiu   $s0, $s0, 1
    li      $t7, 12
    blt     $s0, $t7, p_loop
    nop

    move    $v0, $s1
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop