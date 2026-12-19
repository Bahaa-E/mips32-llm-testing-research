probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_run
    nop
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop

p_run:
    addi    $t0, $zero, 0          # best = 0
    addi    $t1, $zero, 0          # cur  = 0
    addi    $t2, $zero, 0          # i    = 0
    beq     $a1, $zero, p_ret
    nop

p_loop:
    sll     $t3, $t2, 2
    add     $t4, $a0, $t3
    lw      $t5, 0($t4)            # arr[i]
    beq     $t2, $zero, p_set
    nop
    sll     $t6, $t2, 2
    add     $t7, $a0, $t6
    addi    $t6, $t6, -4
    lw      $t8, -4($t7)           # arr[i-1]
    slt     $t9, $t8, $t5
    beq     $t9, $zero, p_reset
    nop

p_set:
    addi    $t1, $t1, 1
    slt     $t9, $t0, $t1
    beq     $t9, $zero, p_next
    nop
    add     $t0, $t1, $zero
    j       p_next
    nop

p_reset:
    addi    $t1, $zero, 1

p_next:
    addi    $t2, $t2, 1
    slt     $t9, $t2, $a1
    bne     $t9, $zero, p_loop
    nop

p_ret:
    add     $v0, $t0, $zero
    jr      $ra
    nop