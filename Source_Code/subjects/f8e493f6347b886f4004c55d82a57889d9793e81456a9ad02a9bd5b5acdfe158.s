probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save $a0 (x)
    sw      $a1, 4($sp)            # Save $a1 (y)

    # Load arguments into registers
    lw      $t0, 8($sp)            # $t0 = x
    lw      $t1, 4($sp)            # $t1 = y

    # Perform addition and check for carry
    addu    $v0, $t0, $t1          # $v0 = x + y (low 32 bits)
    sltu    $t2, $v0, $t0          # Check if carry occurred ($t2 = 1 if carry, else 0)

    # Set $v0 to 0 or 1 based on carry
    li      $v0, 0                 # Assume no carry
    bnez    $t2, p_carry           # If carry, set $v0 to 1
    nop

    # Restore registers and return
    j       p_return
    nop

p_carry:
    li      $v0, 1                 # Set $v0 to 1 (carry occurred)
    nop

p_return:
    # Restore saved registers and deallocate stack
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop