.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 8($sp)

    # Load argument x into $t0
    move $t0, $a0

    # Handle special case for x == 0
    li $v0, 1          # Assume 1 digit for 0
    beqz $t0, p_return # Branch if x is 0
    nop

    # Determine if x is negative and take abs(x)
    slt $t1, $t0, $zero # $t1 = (x < 0)
    movn $t0, $t0, $t1  # $t0 = abs(x) if x < 0, else x

    # Count digits using log10 approximation
    li $t1, 0           # digit count
p_count_loop:
    beqz $t0, p_count_done
    nop
    srl $t0, $t0, 3     # Approximate division by 10 (log10)
    addi $t1, $t1, 1
    j p_count_loop
    nop
p_count_done:

    # Add 1 to account for remainder
    addi $t1, $t1, 1

    # Return digit count in $v0
    move $v0, $t1

p_return:
    # Restore registers and return
    lw $a0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra
    nop