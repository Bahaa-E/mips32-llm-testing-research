probe:
    # Preserve $s0
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value
    move    $s0, $a0
    bgez    $s0, p_init
    nop
    subu    $s0, $zero, $s0

p_init:
    # Initialize count to 1
    li      $v0, 1

p_loop:
    # If x < 10, we are done
    li      $t0, 10
    bltu    $s0, $t0, p_exit
    nop

    # x = x / 10
    divu    $s0, $t0
    mflo    $s0
    
    # count++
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