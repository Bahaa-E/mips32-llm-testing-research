probe:
    # Save caller-saved registers if needed (not required here as per problem statement)
    
    # Compare x ($a0) and y ($a1)
    slt $t0, $a0, $a1  # $t0 = 1 if x < y, else 0
    sltu $t1, $a0, $a1 # $t1 = 1 if x < y (unsigned), else 0
    
    # Determine result based on comparison
    li $v0, 0          # Default: x == y
    bne $t0, $t1, p_signed_diff # If signed and unsigned comparisons differ, x < y (signed)
    bgtz $t1, p_y_greater # If x < y (unsigned)
    j p_end

p_signed_diff:
    li $v0, -1         # x < y (signed), return -1
    j p_end

p_y_greater:
    li $v0, 1          # x > y (unsigned), return 1
    j p_end

p_end:
    # Restore caller-saved registers if needed (not required here)
    jr $ra             # Return to caller
    nop                # Explicit nop after control transfer