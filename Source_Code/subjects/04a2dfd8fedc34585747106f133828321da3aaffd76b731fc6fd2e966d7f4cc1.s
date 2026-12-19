probe:
    # Preserve $s registers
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

    # Calculate abs(a0)
    move    $s0, $a0
    slt     $t0, $s0, $zero
    beq     $t0, $zero, p_abs_y
    nop
    subu    $s0, $zero, $s0

p_abs_y:
    # Calculate abs(a1)
    move    $s1, $a1
    slt     $t0, $s1, $zero
    beq     $t0, $zero, p_gcd_loop
    nop
    subu    $s1, $zero, $s1

p_gcd_loop:
    # If s1 == 0, return s0
    beq     $s1, $zero, p_done
    nop

    # Remainder: s2 = s0 % s1
    divu    $s0, $s1
    mfhi    $s2
    
    # Update: s0 = s1, s1 = s2
    move    $s0, $s1
    move    $s1, $s2
    j       p_gcd_loop
    nop

p_done:
    move    $v0, $s0

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop