.text

probe:
    # Save caller-saved registers and return address
    addi $sp, $sp, -24
    sw $ra, 20($sp)
    sw $s0, 16($sp)
    sw $s1, 12($sp)
    sw $s2, 8($sp)
    sw $s3, 4($sp)
    sw $s4, 0($sp)

    # Load argument x into $s0
    move $s0, $a0

    # Sign-extend low 12 bits of x
    and $s1, $s0, 0x00000FFF  # Extract low 12 bits
    sll $s2, $s1, 20           # Shift left to check sign bit
    sra $s2, $s2, 20           # Shift right to sign-extend
    or $s1, $s1, $s2           # Combine sign-extended result

    # Move result to $v0
    move $v0, $s1

    # Restore saved registers
    lw $s4, 0($sp)
    lw $s3, 4($sp)
    lw $s2, 8($sp)
    lw $s1, 12($sp)
    lw $s0, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24

    # Return to caller
    jr $ra
    nop

.end