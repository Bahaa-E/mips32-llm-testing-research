probe:
    li      $v0, 0              # result = 0
    li      $t0, 0              # index = 0
    beq     $a2, $zero, p_ret   # length 0 → done
    nop
p_loop:
    sll     $t1, $t0, 2         # byte offset = index * 4
    add     $t2, $a0, $t1       # address of arr1[index]
    add     $t3, $a1, $t1       # address of arr2[index]
    lw      $t4, 0($t2)         # load arr1[index]
    lw      $t5, 0($t3)         # load arr2[index]
    bne     $t4, $t5, p_next    # skip if not equal
    nop
    addi    $v0, $v0, 1         # increment match count
p_next:
    addi    $t0, $t0, 1         # index++
    blt     $t0, $a2, p_loop    # continue while index < length
    nop
p_ret:
    jr      $ra                 # return to caller
    nop