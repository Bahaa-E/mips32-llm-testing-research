probe:
    # Save caller-saved registers if needed (not required here as per problem statement)
    
    # Compare x ($a0) and y ($a1)
    slt $t0, $a0, $a1          # $t0 = 1 if x < y, else 0
    sltu $t1, $a1, $a0         # $t1 = 1 if y < x, else 0

    # Determine result based on comparison
    beq $t0, $zero, p_not_less  # If x >= y, skip setting -1
    li $v0, -1                 # Return -1 if x < y
    jr $ra
    nop

p_not_less:
    beq $t1, $zero, p_equal    # If not (y < x), check if equal
    li $v0, 1                  # Return 1 if x > y
    jr $ra
    nop

p_equal:
    li $v0, 0                  # Return 0 if x == y
    jr $ra
    nop