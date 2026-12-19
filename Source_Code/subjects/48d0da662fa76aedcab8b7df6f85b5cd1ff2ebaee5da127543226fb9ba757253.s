probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    sw      $s4, 0($sp)

    move    $s0, $a0
    move    $s1, $a1
    move    $s2, $a2

    # Sort s0, s1, s2 so that s0 <= s1 <= s2
    # Compare s0 and s1
    slt     $t0, $s0, $s1
    beq     $t0, $zero, p_skip_swap01
    nop
    move    $t3, $s0
    move    $s0, $s1
    move    $s1, $t3
p_skip_swap01:

    # Compare s1 and s2
    slt     $t0, $s1, $s2
    beq     $t0, $zero, p_skip_swap12
    nop
    move    $t3, $s1
    move    $s1, $s2
    move    $s2, $t3
p_skip_swap12:

    # Compare s0 and s1 again (in case of swap cascade)
    slt     $t0, $s0, $s1
    beq     $t0, $zero, p_sorted
    nop
    move    $t3, $s0
    move    $s0, $s1
    move    $s1, $t3
p_sorted:

    # Median is now in s1
    move    $v0, $s1

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    lw      $s4, 0($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop