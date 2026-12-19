probe:
    # Save caller-saved registers if needed (not required here as per problem statement)
    
    # Compare x ($a0) and y ($a1)
    slt $t0, $a0, $a1  # $t0 = 1 if x < y, else 0
    sltu $t1, $a0, $a1 # $t1 = 1 if x < y (unsigned), else 0
    
    # Determine result based on comparison
    li $v0, 0          # Default: x == y
    bne $t0, $t1, p_signed_diff # If signed and unsigned comparisons differ, x < y (signed)
    bgtz $t1, p_return_1 # If x < y (unsigned), return -1
    j p_return_0        # Otherwise, return 0

p_signed_diff:
    li $v0, -1          # Return -1 if signed comparison differs from unsigned
    j p_return          # Jump to return point

p_return_1:
    li $v0, 1           # Return 1 if x > y (unsigned)
    j p_return          # Jump to return point

p_return_0:
    nop                 # Explicit nop after control transfer
    j p_return          # Jump to return point

p_return:
    nop                 # Explicit nop after control transfer
    jr $ra              # Return to caller
    nop                 # Explicit nop after control transfer