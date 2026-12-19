probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = operand1
    move    $s1, $a1           # $s1 = operand2
    add     $s2, $s0, $s1      # $s2 = operand1 + operand2

    slt     $at, $s0, $zero    # Is operand1 negative?
    slt     $t0, $s1, $zero    # Is operand2 negative?
    slt     $t1, $s2, $zero    # Is result negative?

    bne     $at, $t0, p_overflow_check  # If signs differ, no overflow
    nop

    bne     $at, $t1, p_no_overflow  # If signs agree and result sign differs, overflow
    nop

    j       p_no_overflow
    nop

p_overflow_check:
    bnez    $at, p_neg_overflow  # If operand1 negative, check for neg overflow
    nop

    j       p_pos_overflow
    nop

p_neg_overflow:
    li      $v0, 0x80000000     # Return min int (saturated)
    j       p_exit
    nop

p_pos_overflow:
    li      $v0, 0x7FFFFFFF     # Return max int (saturated)
    j       p_exit
    nop

p_no_overflow:
    move    $v0, $s2            # Return unsaturated result

p_exit:
    lw      $s2, 0($sp)         # Restore $s2
    lw      $s1, 4($sp)         # Restore $s1
    lw      $s0, 8($sp)         # Restore $s0
    lw      $ra, 12($sp)        # Restore return address
    addiu   $sp, $sp, 16        # Deallocate stack space
    jr      $ra                 # Return to caller
    nop