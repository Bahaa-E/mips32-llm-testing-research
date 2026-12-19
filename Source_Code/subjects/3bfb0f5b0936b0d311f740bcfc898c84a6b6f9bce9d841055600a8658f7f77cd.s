probe:
    # Preserve $s0-$s7 (though not strictly needed for this logic, per requirements)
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

    # Move arguments to s-registers for sorting
    move    $s0, $a0
    move    $s1, $a1
    move    $s2, $a2

    # Sort $s0, $s1: ensure $s0 <= $s1
    slt     $t0, $s1, $s0
    beq     $t0, $zero, p_sort2
    nop
    move    $t1, $s0
    move    $s0, $s1
    move    $s1, $t1

p_sort2:
    # Sort $s1, $s2: ensure $s1 <= $s2
    slt     $t0, $s2, $s1
    beq     $t0, $zero, p_sort3
    nop
    move    $t1, $s1
    move    $s1, $s2
    move    $s2, $t1

p_sort3:
    # Re-sort $s0, $s1: ensure $s0 <= $s1
    slt     $t0, $s1, $s0
    beq     $t0, $zero, p_done
    nop
    move    $t1, $s0
    move    $s0, $s1
    move    $s1, $t1

p_done:
    # Median is now in $s1
    move    $v0, $s1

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