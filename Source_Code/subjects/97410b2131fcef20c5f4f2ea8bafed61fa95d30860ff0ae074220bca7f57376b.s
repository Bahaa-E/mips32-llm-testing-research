probe:
    li   $t0, 1              # best = 1 (minimum run length)
    li   $t1, 1              # current run length
    addi $t2, $zero, 1       # index i = 1
    beq  $a1, $zero, p_ret   # if length == 0, return 0
    nop
    beq  $a1, 1, p_ret       # if length == 1, best is already 1
    nop

p_loop:
    sll  $t3, $t2, 2         # byte offset = i * 4
    add  $t4, $a0, $t3       # address of arr[i]
    lw   $t5, 0($t4)         # t5 = arr[i]
    addi $t6, $t2, -1        # i - 1
    sll  $t7, $t6, 2         # byte offset = (i-1) * 4
    add  $t8, $a0, $t7       # address of arr[i-1]
    lw   $t9, 0($t8)         # t9 = arr[i-1]
    slt  $s1, $t9, $t5       # s1 = 1 if arr[i-1] < arr[i]
    beq  $s1, $zero, p_reset # if not strictly increasing, reset run
    nop
    addi $t1, $t1, 1         # current++
    j    p_check
    nop

p_reset:
    li   $t1, 1              # current = 1

p_check:
    slt  $s2, $t0, $t1       # s2 = 1 if best < current
    beq  $s2, $zero, p_next  # if best >= current, skip update
    nop
    move $t0, $t1            # best = current

p_next:
    addi $t2, $t2, 1         # i++
    slt  $s3, $t2, $a1       # s3 = 1 if i < length
    bne  $s3, $zero, p_loop  # continue if more elements
    nop

p_ret:
    move $v0, $t0            # return best (or 0 if empty)
    jr   $ra
    nop