probe:
    # Preserve $s0-$s7, $fp, $gp (if used) and return address
    subu    $sp, $sp, 40
    sw      $ra, 36($sp)
    sw      $s0, 32($sp)
    sw      $s1, 28($sp)
    sw      $s2, 24($sp)
    sw      $s3, 20($sp)
    sw      $s4, 16($sp)
    sw      $s5, 12($sp)
    sw      $s6, 8($sp)
    sw      $s7, 4($sp)

    # Calculate abs(a0)
    slt     $t0, $a0, $zero
    beq     $t0, $zero, p_abs_a1
    nop
    subu    $a0, $zero, $a0

p_abs_a1:
    # Calculate abs(a1)
    slt     $t0, $a1, $zero
    beq     $t0, $zero, p_gcd_loop
    nop
    subu    $a1, $zero, $a1

p_gcd_loop:
    # Euclidean algorithm: gcd(a, b)
    # If b == 0, return a
    beq     $a1, $zero, p_done
    nop
    
    # Remainder: a = a % b
    divu    $a0, $a1
    mfhi    $t0
    
    # Swap: a = b, b = remainder
    move    $a0, $a1
    move    $a1, $t0
    j       p_gcd_loop
    nop

p_done:
    move    $v0, $a0

    # Restore registers
    lw      $ra, 36($sp)
    lw      $s0, 32($sp)
    lw      $s1, 28($sp)
    lw      $s2, 24($sp)
    lw      $s3, 20($sp)
    lw      $s4, 16($sp)
    lw      $s5, 12($sp)
    lw      $s6, 8($sp)
    lw      $s7, 4($sp)
    addu    $sp, $sp, 40
    jr      $ra
    nop