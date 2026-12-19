probe:
    # Save $s0, $s1, $s2 to stack
    subu    $sp, $sp, 12
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)

    li      $v0, 0          # max_run = 0
    blez    $a1, p_exit     # if length <= 0, return 0

    li      $s0, 1          # current_run = 1
    li      $s1, 1          # i = 1
    lw      $s2, 0($a0)     # prev_val = array[0]

p_loop:
    bge     $s1, $a1, p_check_final
    nop

    sll     $t0, $s1, 2     # offset = i * 4
    addu    $t0, $t0, $a0   # addr = base + offset
    lw      $t1, 0($t0)     # curr_val = array[i]

    bne     $t1, $s2, p_reset
    nop

    addi    $s0, $s0, 1     # current_run++
    j       p_next
    nop

p_reset:
    ble     $s0, $v0, p_skip_update
    nop
    move    $v0, $s0        # max_run = current_run
p_skip_update:
    li      $s0, 1          # current_run = 1
    move    $s2, $t1        # prev_val = curr_val

p_next:
    addi    $s1, $s1, 1     # i++
    j       p_loop
    nop

p_check_final:
    ble     $s0, $v0, p_exit
    nop
    move    $v0, $s0        # max_run = current_run

p_exit:
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    addu    $sp, $sp, 12
    jr      $ra
    nop