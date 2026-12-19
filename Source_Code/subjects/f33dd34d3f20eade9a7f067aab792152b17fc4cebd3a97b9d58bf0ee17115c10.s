probe:
    # Preserve registers on the stack
    subu    $sp, $sp, 36
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)

    move    $t0, $a0        # $t0 = input value
    li      $v0, 0          # $v0 = result (reversed)
    li      $t1, 32         # $t1 = loop counter

p_loop:
    sll     $v0, $v0, 1     # Shift result left
    andi    $t2, $t0, 1     # Extract LSB of input
    or      $v0, $v0, $t2   # Place LSB into result
    srl     $t0, $t0, 1     # Shift input right
    subu    $t1, $t1, 1     # Decrement counter
    bne     $t1, $zero, p_loop
    nop                     # Explicit delay slot

    # Restore registers
    lw      $ra, 32($sp)
    lw      $s7, 28($sp)
    lw      $s6, 24($sp)
    lw      $s5, 20($sp)
    lw      $s4, 16($sp)
    lw      $s3, 12($sp)
    lw      $s2, 8($sp)
    lw      $s1, 4($sp)
    lw      $s0, 0($sp)
    addu    $sp, $sp, 36

    jr      $ra
    nop                     # Explicit delay slot