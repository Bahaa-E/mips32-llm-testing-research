probe:
    # Preserve $s registers used for absolute values
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Calculate abs(a0)
    move    $s0, $a0
    bgez    $s0, p_abs_y
    nop
    negu    $s0, $s0

p_abs_y:
    # Calculate abs(a1)
    move    $s1, $a1
    bgez    $s1, p_gcd_loop
    nop
    negu    $s1, $s1

p_gcd_loop:
    # If s1 == 0, return s0
    beq     $s1, $zero, p_done
    nop

    # Euclidean algorithm: (a, b) -> (b, a % b)
    divu    $s0, $s1
    mfhi    $t0         # t0 = a % b
    move    $s0, $s1     # a = b
    move    $s1, $t0     # b = remainder
    j       p_gcd_loop
    nop

p_done:
    move    $v0, $s0
    
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    
    jr      $ra
    nop