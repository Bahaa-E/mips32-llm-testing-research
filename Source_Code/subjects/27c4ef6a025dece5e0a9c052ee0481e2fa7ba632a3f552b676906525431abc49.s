.text

probe:
    # Save caller-saved registers and return address
    addi $sp, $sp, -24
    sw $ra, 20($sp)
    sw $s0, 16($sp)
    sw $s1, 12($sp)
    sw $s2, 8($sp)

    # Load argument x into $s0
    move $s0, $a0

    # Sign-extend low 12 bits of x
    and $s1, $s0, 0x00000FFF  # Extract low 12 bits
    sll $s2, $s1, 20           # Shift left to check sign bit
    sra $s2, $s2, 20           # Sign-extend
    or $v0, $s2, $s1           # Combine sign-extended bits with original low 12 bits

    # Restore saved registers
    lw $s2, 8($sp)
    lw $s1, 12($sp)
    lw $s0, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24

    # Return
    jr $ra
    nop