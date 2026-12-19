probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = operand1
    move    $s1, $a1           # $s1 = operand2
    add     $s2, $s0, $s1      # $s2 = operand1 + operand2

    slt     $at, $s0, $zero    # Check if operand1 < 0
    slt     $t0, $s1, $zero    # Check if operand2 < 0
    slt     $t1, $s2, $zero    # Check if result < 0

    and     $t2, $at, $t0      # Both operands negative?
    and     $t3, $at, $t1      # operand1 negative and result negative?
    and     $t4, $t0, $t1      # operand2 negative and result negative?

    or      $t5, $t2, $t3      # Either both negative or operand1 neg & result neg
    or      $t6, $t5, $t4      # Any of the above conditions true?

    bnez    $t6, p_saturate    # If true, saturate
    nop

    move    $v0, $s2           # Return result
    j       p_exit             # Exit
    nop

p_saturate:
    slt     $at, $s0, $s1      # operand1 < operand2?
    bnez    $at, p_min         # If true, result = 0x80000000
    nop
    j       p_max              # Else, result = 0x7FFFFFFF
    nop

p_min:
    li      $v0, 0x80000000    # Load 0x80000000 into $v0
    j       p_exit             # Exit
    nop

p_max:
    li      $v0, 0x7FFFFFFF    # Load 0x7FFFFFFF into $v0
    j       p_exit             # Exit
    nop

p_exit:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return
    nop