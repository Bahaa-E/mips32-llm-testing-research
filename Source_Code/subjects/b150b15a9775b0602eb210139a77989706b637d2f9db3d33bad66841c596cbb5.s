probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_count
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_count:
    addiu   $t0, $zero, 1          # t0 = 1 (index)
    slt     $t1, $t0, $a1          # t1 = (1 < length)
    beq     $t1, $zero, p_ret0     # if not, return 0
    nop
    sll     $t2, $t0, 2            # t2 = 4
    add     $t3, $a0, $t2          # t3 = &arr[1]
    lw      $t4, -4($t3)           # t4 = arr[0]
    lw      $t5, 0($t3)            # t5 = arr[1]
    addiu   $t6, $zero, 0          # t6 = count
    addiu   $t7, $zero, 1          # t7 = 1 (loop index)

p_loop:
    slt     $t8, $t7, $a1          # t8 = (index < length)
    beq     $t8, $zero, p_ret      # if not, done
    nop
    slt     $t9, $t4, $t5          # t9 = (prev < cur)
    add     $t6, $t6, $t9          # count += (prev < cur)
    addiu   $t7, $t7, 1            # index++
    addiu   $t3, $t3, 4            # advance pointer
    lw      $t4, 0($t3)            # prev = cur
    lw      $t5, 4($t3)            # cur = next
    j       p_loop
    nop

p_ret:
    move    $v0, $t6
    jr      $ra
    nop

p_ret0:
    move    $v0, $zero
    jr      $ra
    nop