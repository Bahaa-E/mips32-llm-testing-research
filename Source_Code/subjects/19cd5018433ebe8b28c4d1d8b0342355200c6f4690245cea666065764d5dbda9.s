probe:
    # Preserve $s registers used for absolute values
    subu    $sp, $sp, 12
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $ra, 8($sp)

    # Calculate abs(a0)
    move    $s0, $a0
    bgez    $s0, p_abs_y
    nop
    subu    $s0, $zero, $s0

p_abs_y:
    # Calculate abs(a1)
    move    $s1, $a1
    bgez    $s1, p_gcd_loop
    nop
    subu    $s1, $zero, $s1

p_gcd_loop:
    # If s1 == 0, return s0
    beq     $s1, $zero, p_done
    nop

    # Euclidean algorithm: (a, b) = (b, a % b)
    # Remainder in $v0 = s0 % s1
    divu    $s0, $s1
    mfhi    $v0
    
    # Update s0 = s1, s1 = v0
    move    $s0, $s1
    move    $s1, $v0
    j       p_gcd_loop
    nop

p_done:
    move    $v0, $s0
    
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $ra, 8($sp)
    addu    $sp, $sp, 12
    jr      $ra
    nop