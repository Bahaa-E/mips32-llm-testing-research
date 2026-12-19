.text

probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate space for ra and s0
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save s0

    move    $s0, $a0               # s0 = x (input value)
    li      $v0, 0                 # Initialize digit count to 0

p_check_zero:
    beqz    $s0, p_zero_case       # If x == 0, handle special case
    nop

p_make_positive:
    bltz    $s0, p_negate          # If x < 0, make it positive
    nop

p_count_digits:
    addiu   $v0, $v0, 1            # Increment digit count
    divu    $s0, $s0, 10           # Divide x by 10
    bnez    $s0, p_count_digits    # Repeat until x == 0
    nop
    j       p_exit                 # Exit procedure
    nop

p_negate:
    neg     $s0, $s0               # x = -x (make positive)
    j       p_count_digits         # Continue counting digits
    nop

p_zero_case:
    li      $v0, 1                 # Special case: 0 has one digit
    j       p_exit                 # Exit procedure
    nop

p_exit:
    # Restore saved registers and return
    lw      $s0, 8($sp)            # Restore s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop