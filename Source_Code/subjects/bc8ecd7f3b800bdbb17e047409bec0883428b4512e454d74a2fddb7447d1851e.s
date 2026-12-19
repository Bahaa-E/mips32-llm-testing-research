probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = x (input value)
    li      $s1, 0             # $s1 = digit count (initialized to 0)
    li      $s2, 0             # $s2 = sign flag (0 for non-negative, 1 for negative)

p_check_sign:
    slt     $t0, $s0, $zero    # Check if x < 0
    beq     $t0, $zero, p_abs  # If x >= 0, skip negation
    neg     $s0, $s0           # x = -x (make x positive)
    li      $s2, 1             # Set sign flag to 1 (negative)

p_abs:
    addi    $s1, $s1, 1        # Increment digit count
    li      $t0, 10            # $t0 = 10 (base for division)
    div     $s0, $t0           # Divide x by 10
    mflo    $s0                # $s0 = quotient (x / 10)
    mfhi    $t1                # $t1 = remainder (x % 10)
    bnez    $s0, p_abs         # If quotient != 0, repeat division

p_adjust_zero:
    beqz    $s2, p_done        # If sign flag is 0 (non-negative), skip adjustment
    bnez    $s1, p_done        # If digit count > 0, skip adjustment
    addi    $s1, $s1, 1        # Adjust digit count to 1 for zero

p_done:
    move    $v0, $s1           # Return digit count in $v0

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop                        # Explicit nop after control transfer