probe:
    # Preserve $s0
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value
    move    $t0, $a0
    bgez    $t0, p_init
    nop
    subu    $t0, $zero, $t0

p_init:
    # $t0 = abs(x), $v0 = count
    li      $v0, 1
    li      $t1, 10

p_loop:
    # If x < 10, return count
    bltu    $t0, $t1, p_done
    nop
    
    # x = x / 10, count++
    divu    $t0, $t1
    mflo    $t0
    addiu   $v0, $v0, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop