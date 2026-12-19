.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 8($sp)

    # Load argument x into $t0
    move $t0, $a0

    # Handle special case for x = 0
    li $v0, 1          # Assume 1 digit for 0
    beqz $t0, p_return # Branch if x is 0
    nop

    # Determine if x is negative and take abs(x)
    slt $t1, $t0, $zero # $t1 = 1 if x < 0, else 0
    movn $t0, $t0, $t1  # $t0 = abs(x)

    # Count digits using loop
p_count_loop:
    beqz $t0, p_end_count # Branch if $t0 is 0
    nop
    div $t0, $t0, 10    # $t0 = $t0 / 10
    addi $v0, $v0, 1    # Increment digit count
    j p_count_loop
    nop

p_end_count:
    # Restore caller-saved registers and return
p_return:
    lw $a0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra
    nop