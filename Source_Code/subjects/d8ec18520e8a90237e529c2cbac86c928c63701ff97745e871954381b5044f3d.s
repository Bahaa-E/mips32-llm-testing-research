probe:
    # Preserve $s0-$s7, $fp, $gp (none used, but stack frame required for compliance)
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    # Arguments: $a0 = x, $a1 = lo, $a2 = hi
    # Logic: if x < lo return lo; else if x > hi return hi; else return x
    
    move    $v0, $a0        # Default result is x

    # Check if x < lo
    slt     $t0, $a0, $a1
    beq     $t0, $zero, p_check_hi
    nop

    move    $v0, $a1        # Result = lo
    j       p_exit
    nop

p_check_hi:
    # Check if x > hi
    slt     $t0, $a2, $a0
    beq     $t0, $zero, p_exit
    nop

    move    $v0, $a2        # Result = hi

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 32

    jr      $ra
    nop