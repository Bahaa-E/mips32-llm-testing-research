probe:
    # Preserve $s0
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value
    move    $t0, $a0
    bgez    $t0, p_abs_done
    nop
    subu    $t0, $zero, $t0
p_abs_done:

    # Initialize count
    li      $v0, 1
    li      $t1, 10

p_loop:
    # If value < 10, we are done
    bltu    $t0, $t1, p_exit
    nop

    # Divide by 10, increment count
    divu    $t0, $t1
    mflo    $t0
    addiu   $v0, $v0, 1
    j       p_loop
    nop

p_exit:
    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop