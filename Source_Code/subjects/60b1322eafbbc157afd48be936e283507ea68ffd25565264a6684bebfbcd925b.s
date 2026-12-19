probe:
    # Preserve $s0-$s7, $fp, $gp (none used, but stack frame required for alignment)
    addiu   $sp, $sp, -40
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $fp, 32($sp)
    # $gp is caller-saved/preserved by convention, but requested to be preserved
    sw      $gp, 36($sp)

    # Calculate abs(a0)
    slt     $t0, $a0, $zero
    beq     $t0, $zero, p_abs_y
    nop
    subu    $a0, $zero, $a0

p_abs_y:
    # Calculate abs(a1)
    slt     $t0, $a1, $zero
    beq     $t0, $zero, p_gcd_loop
    nop
    subu    $a1, $zero, $a1

p_gcd_loop:
    # If a1 == 0, return a0
    beq     $a1, $zero, p_done
    nop
    
    # Euclidean algorithm: (a, b) -> (b, a % b)
    divu    $a0, $a1
    mfhi    $t0
    move    $a0, $a1
    move    $a1, $t0
    j       p_gcd_loop
    nop

p_done:
    move    $v0, $a0

    # Restore registers
    lw      $gp, 36($sp)
    lw      $fp, 32($sp)
    lw      $s7, 28($sp)
    lw      $s6, 24($sp)
    lw      $s5, 20($sp)
    lw      $s4, 16($sp)
    lw      $s3, 12($sp)
    lw      $s2, 8($sp)
    lw      $s1, 4($sp)
    lw      $s0, 0($sp)
    addiu   $sp, $sp, 40

    jr      $ra
    nop