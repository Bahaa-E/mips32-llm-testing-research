probe:
    beq $a1, $zero, p_empty
    nop

    lw  $t2, 0($a0)        # prev = array[0]
    li  $t4, 1             # cur_run = 1
    li  $t5, 1             # max_run = 1
    addi $t0, $a0, 4       # ptr -> array[1]
    addi $t6, $a1, -1      # count = n - 1

p_loop:
    beq $t6, $zero, p_done
    nop

    lw  $t3, 0($t0)        # cur = *ptr
    beq $t3, $t2, p_same
    nop

    move $t2, $t3          # prev = cur
    li  $t4, 1             # cur_run = 1
    j   p_check
    nop

p_same:
    addi $t4, $t4, 1       # cur_run++

p_check:
    slt $t7, $t5, $t4      # t7 = (max_run < cur_run)
    beq $t7, $zero, p_next
    nop
    move $t5, $t4          # max_run = cur_run

p_next:
    addi $t0, $t0, 4
    addi $t6, $t6, -1
    j   p_loop
    nop

p_done:
    move $v0, $t5
    jr  $ra
    nop

p_empty:
    li  $v0, 0
    jr  $ra
    nop