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
    addiu   $t0, $zero, 1          # t0 = 1 (loop counter)
    li      $v0, 0                 # v0 = 0 (rise count)
    beq     $a1, $t0, p_ret        # if length == 1, no adjacent pairs
    nop
    blez    $a1, p_ret             # if length <= 0, no pairs
    nop
    lw      $t1, 0($a0)            # t1 = arr[0] (previous element)
    addiu   $t2, $zero, 1          # t2 = 1 (index)

p_loop:
    bge     $t2, $a1, p_ret        # if index >= length, done
    nop
    sll     $t3, $t2, 2            # t3 = index * 4
    add     $t4, $a0, $t3          # t4 = &arr[index]
    lw      $t5, 0($t4)            # t5 = arr[index] (current element)
    slt     $t6, $t1, $t5          # t6 = 1 if previous < current (strict rise)
    add     $v0, $v0, $t6          # v0 += t6
    nop
    move    $t1, $t5               # t1 = current (becomes previous)
    addiu   $t2, $t2, 1            # index++
    j       p_loop
    nop

p_ret:
    jr      $ra
    nop