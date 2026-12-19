probe:
    li      $v0, 0              # default: arrays are equal
    ble     $a2, $zero, p_ret   # length 0 means equal
    nop
    move    $t0, $zero          # element index i = 0

p_loop:
    sll     $t1, $t0, 2         # byte offset = i * 4
    add     $t2, $a0, $t1       # address of arr1[i]
    add     $t3, $a1, $t1       # address of arr2[i]
    lw      $t4, 0($t2)         # load arr1[i]
    lw      $t5, 0($t3)         # load arr2[i]
    slt     $t6, $t4, $t5       # arr1[i] < arr2[i] ?
    beq     $t6, $zero, p_ge    # not less, check greater
    nop
    li      $v0, -1             # arr1 < arr2
    j       p_ret
    nop

p_ge:
    slt     $t6, $t5, $t4       # arr2[i] < arr1[i] ?
    beq     $t6, $zero, p_next  # equal at this position
    nop
    li      $v0, 1              # arr1 > arr2
    j       p_ret
    nop

p_next:
    addi    $t0, $t0, 1         # advance to next index
    blt     $t0, $a2, p_loop    # more elements to compare?
    nop

p_ret:
    jr      $ra
    nop