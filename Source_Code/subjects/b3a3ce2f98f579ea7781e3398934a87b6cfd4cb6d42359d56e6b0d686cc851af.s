probe:
    li      $v0, 0              # result = 0
    slti    $t0, $a1, 2         # length < 2?
    bne     $t0, $zero, p_ret
    nop
    li      $t0, 0              # i = 0

p_loop:
    sll     $t1, $t0, 2         # byte offset = i * 4
    add     $t2, $a0, $t1       # &arr[i]
    lw      $t3, 0($t2)         # arr[i]
    add     $t4, $t2, 4         # &arr[i+1]
    lw      $t5, 0($t4)         # arr[i+1]
    slt     $t6, $t3, $t5       # arr[i] < arr[i+1]?
    add     $v0, $v0, $t6       # result += (arr[i] < arr[i+1])
    addi    $t0, $t0, 1         # i++
    slt     $t7, $t0, $a1       # i < length?
    bne     $t7, $zero, p_loop
    nop

p_ret:
    jr      $ra
    nop