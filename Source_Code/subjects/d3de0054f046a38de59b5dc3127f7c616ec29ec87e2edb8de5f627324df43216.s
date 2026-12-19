probe:
    addi    $sp, $sp, -20       # Allocate stack frame
    sw      $s0, 0($sp)         # Save s-registers
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $ra, 16($sp)

    li      $v0, 0              # max_run = 0
    blez    $a1, p_done         # If length <= 0, return 0

    li      $s0, 1              # current_run = 1
    li      $s1, 1              # i = 1
    lw      $s2, 0($a0)         # prev_val = array[0]
    li      $v0, 1              # max_run = 1

p_loop:
    bge     $s1, $a1, p_done    # If i >= length, done
    nop

    sll     $t0, $s1, 2         # offset = i * 4
    add     $t0, $t0, $a0       # addr = base + offset
    lw      $s3, 0($t0)         # curr_val = array[i]

    bne     $s3, $s2, p_reset   # If curr != prev, reset run
    nop

    addi    $s0, $s0, 1         # current_run++
    j       p_check_max
    nop

p_reset:
    move    $s0, 1              # current_run = 1
    move    $s2, $s3            # prev_val = curr_val

p_check_max:
    ble     $s0, $v0, p_next    # If current_run <= max_run, skip
    nop
    move    $v0, $s0            # max_run = current_run

p_next:
    addi    $s1, $s1, 1         # i++
    j       p_loop
    nop

p_done:
    lw      $s0, 0($sp)         # Restore s-registers
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $ra, 16($sp)
    addi    $sp, $sp, 20        # Deallocate stack
    jr      $ra                 # Return
    nop