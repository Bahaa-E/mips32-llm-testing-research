probe:
    beq  $a1, $zero, p_ret_zero
     nop

    li   $v0, 1              # best run so far
    li   $t0, 1              # current run length
    lw   $t1, 0($a0)         # previous value
    addi $t2, $a0, 4         # pointer to next element
    addi $t3, $a1, -1        # elements left to examine

p_loop:
    beq  $t3, $zero, p_done
     nop

    lw   $t4, 0($t2)         # current value
    bne  $t4, $t1, p_break
     nop

    addi $t0, $t0, 1         # extend current run
    ble  $t0, $v0, p_next
     nop
    move $v0, $t0            # new best
    j    p_next
     nop

p_break:
    li   $t0, 1              # new run starts here
    move $t1, $t4            # update previous value

p_next:
    addi $t2, $t2, 4
    addi $t3, $t3, -1
    j    p_loop
     nop

p_done:
    j    p_ret
     nop

p_ret_zero:
    li   $v0, 0

p_ret:
    jr   $ra
     nop