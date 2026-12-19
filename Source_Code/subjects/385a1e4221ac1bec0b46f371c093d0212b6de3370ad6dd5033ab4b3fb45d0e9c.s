probe:
    # Save caller-saved registers if needed (not required here as per problem statement)
    
    # Compare x ($a0) and y ($a1)
    slt $t0, $a0, $a1          # $t0 = 1 if x < y, else 0
    sltu $t1, $a0, $a1         # $t1 = 1 if x < y (unsigned), else 0
    bne $t0, $t1, p_signed_lt  # If signed and unsigned comparisons differ, x < y (signed)
    
    # If signed and unsigned comparisons agree:
    bne $t0, $zero, p_lt       # If x < y (unsigned), branch to p_lt
    bne $a0, $a1, p_gt         # If x != y and not less, x > y
    j p_eq                     # If x == y, return 0

p_signed_lt:
    # Signed comparison indicated x < y, but unsigned did not
    # This case is impossible in MIPS32 since slt and sltu behave the same for 32-bit words
    # However, for educational purposes, handle it explicitly
    li $v0, -1                 # Return -1 (impossible case, but handled)
    jr $ra
    nop

p_lt:
    li $v0, -1                 # Return -1 if x < y (unsigned)
    jr $ra
    nop

p_gt:
    li $v0, 1                  # Return 1 if x > y (unsigned)
    jr $ra
    nop

p_eq:
    li $v0, 0                  # Return 0 if x == y
    jr $ra
    nop