probe:
    # Preserve $s0-$s7 and $fp on the stack
    subu    $sp, $sp, 36
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $fp, 32($sp)
    move    $fp, $sp

    # Initialize registers
    move    $t0, $a0        # $t0 = input value
    li      $v0, 0          # $v0 = result (reversed)
    li      $t1, 32         # $t1 = loop counter

p_loop:
    beq     $t1, $zero, p_done
    nop

    # Shift result left to make room
    sll     $v0, $v0, 1
    nop

    # Extract LSB of input and OR into result
    andi    $t2, $t0, 1
    or      $v0, $v0, $t2
    nop

    # Shift input right to process next bit
    srl     $t0, $t0, 1
    nop

    # Decrement counter
    subu    $t1, $t1, 1
    j       p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $fp, 32($sp)
    addu    $sp, $sp, 36

    jr      $ra
    nop