probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)

    # abs(x) in $t0
    li      $t1, 0
    sra     $t2, $a0, 31
    subu    $t0, $t2, $a0
    bne     $t2, $t1, p_abs_x_done
     nop
    move    $t0, $a0
p_abs_x_done:

    # abs(y) in $t1
    li      $t2, 0
    sra     $t3, $a1, 31
    subu    $t4, $t3, $a1
    bne     $t3, $t2, p_abs_y_done
     nop
    move    $t1, $a1
p_abs_y_done:

    # if either is zero, return 0
    beq     $t0, $t1, p_ret_zero
     nop

p_loop:
    # a = max(a,b), b = min(a,b), then b = a mod b
    ble     $t0, $t1, p_swap
     nop
    move    $t3, $t0
    move    $t0, $t1
    move    $t1, $t3
p_swap:
    div     $t0, $t1
    mfhi    $t2
    beq     $t2, $zero, p_ret
     nop
    move    $t0, $t1
    move    $t1, $t2
    bne     $t1, $zero, p_loop
     nop

p_ret:
    move    $v0, $t0
    lw      $ra, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
     nop

p_ret_zero:
    li      $v0, 0
    lw      $ra, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
     nop