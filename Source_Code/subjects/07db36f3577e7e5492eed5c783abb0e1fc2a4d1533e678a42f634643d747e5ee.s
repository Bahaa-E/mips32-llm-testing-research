probe:
    # Save caller-saved registers if needed (not required here as per problem statement)
    
    # Compare x ($a0) and y ($a1)
    slt $t0, $a0, $a1          # $t0 = 1 if x < y, else 0
    sltu $t1, $a1, $a0         # $t1 = 1 if y < x, else 0

    # Determine result based on comparison
    beq $t0, $zero, p_not_less  # If x < y, result is -1
    addi $v0, $zero, -1         # Return -1
    j p_end

p_not_less:
    beq $t1, $zero, p_equal     # If not (y < x), check if equal
    addi $v0, $zero, 1          # Return 1
    j p_end

p_equal:
    addi $v0, $zero, 0          # Return 0

p_end:
    # Restore caller-saved registers if needed (not required here)
    jr $ra                      # Return to caller
    nop                         # Explicit nop after control transfer