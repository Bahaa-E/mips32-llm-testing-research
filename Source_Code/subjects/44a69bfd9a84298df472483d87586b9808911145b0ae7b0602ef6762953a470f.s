probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_body
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_body:
    addiu   $t0, $zero, 0          # i = 0
    addiu   $t1, $zero, 0          # count = 0
    addiu   $t2, $a1, -1           # n - 1
    slti    $t3, $a1, 2            # length < 2?
    bne     $t3, $zero, p_ret
    nop
p_loop:
    slt     $t3, $t2, $t0          # i >= n-1?
    bne     $t3, $zero, p_ret
    nop
    sll     $t4, $t0, 2
    add     $t4, $t4, $a0
    lw      $t5, 0($t4)            # a[i]
    lw      $t6, 4($t4)            # a[i+1]
    beq     $t5, $zero, p_skip
    nop
    beq     $t6, $zero, p_skip
    nop
    srl     $t7, $t5, 31           # sign bit of a[i]
    srl     $t8, $t6, 31           # sign bit of a[i+1]
    bne     $t7, $t8, p_incr
    nop
p_skip:
    addiu   $t0, $t0, 1
    j       p_loop
    nop
p_incr:
    addiu   $t1, $t1, 1
    addiu   $t0, $t0, 1
    j       p_loop
    nop
p_ret:
    add     $v0, $t1, $zero
    jr      $ra
    nop