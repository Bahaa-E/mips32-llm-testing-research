probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = operand1
    move    $s1, $a1           # $s1 = operand2
    add     $s2, $s0, $s1      # $s2 = operand1 + operand2

    slt     $t0, $s2, $s0      # Check if result < operand1 (overflow)
    slt     $t1, $s2, $s1      # Check if result < operand2 (overflow)
    or      $t2, $t0, $t1      # $t2 = 1 if overflow, 0 otherwise

    sltu    $t3, $s0, $zero    # Check if operand1 < 0
    sltu    $t4, $s1, $zero    # Check if operand2 < 0
    sltu    $t5, $s2, $zero    # Check if result < 0

    and     $t6, $t3, $t4      # Both operands negative?
    and     $t7, $t3, $t5      # Operand1 and result negative?
    and     $t8, $t4, $t5      # Operand2 and result negative?

    or      $t9, $t7, $t8      # Result negative and one operand negative?
    xori    $t9, $t9, 1        # Invert to check for both negative or both positive

    and     $t2, $t2, $t9      # Overflow only if signs match

    li      $v0, 0x7FFFFFFF    # Maximum positive value
    li      $t3, 0x80000000    # Minimum negative value

    move    $v0, $s2           # Default result is the sum

    beqz    $t2, p_no_overflow # If no overflow, skip saturation
    nop

    bnez    $t5, p_neg_sat     # If result < 0, saturate to min
    nop
    j       p_pos_sat          # Otherwise, saturate to max
    nop

p_neg_sat:
    move    $v0, $t3           # Saturate to minimum negative value
    j       p_exit
    nop

p_pos_sat:
    move    $v0, $v0           # Saturate to maximum positive value
    j       p_exit
    nop

p_no_overflow:
    move    $v0, $s2           # No saturation needed

p_exit:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop