probe:
    # Save $s0 to preserve it (only one needed for temporary storage)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Move arguments to $s0, $t0, $t1 for comparison
    move    $s0, $a0
    move    $t0, $a1
    move    $t1, $a2

    # Sort $s0, $t0: if $s0 <= $t0, skip swap
    slt     $t2, $t0, $s0
    beq     $t2, $zero, p_sort2
    nop
    move    $t3, $s0
    move    $s0, $t0
    move    $t0, $t3

p_sort2:
    # Sort $t0, $t1: if $t0 <= $t1, skip swap
    slt     $t2, $t1, $t0
    beq     $t2, $zero, p_sort3
    nop
    move    $t3, $t0
    move    $t0, $t1
    move    $t1, $t3

p_sort3:
    # Re-sort $s0, $t0: if $s0 <= $t0, median is $t0
    slt     $t2, $t0, $s0
    beq     $t2, $zero, p_done
    nop
    move    $t3, $s0
    move    $s0, $t0
    move    $t0, $t3

p_done:
    # Median is now in $t0
    move    $v0, $t0

    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop