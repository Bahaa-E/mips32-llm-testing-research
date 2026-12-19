probe:
    # Save caller-saved registers if needed (not required here as per problem statement)
    
    # Compare x ($a0) and y ($a1)
    slt $t0, $a0, $a1          # $t0 = 1 if x < y, else 0
    sltu $t1, $a1, $a0         # $t1 = 1 if y < x, else 0

    # Determine result based on comparison
    beq $t0, $zero, p_not_less  # If x < y, result is -1
    li $v0, -1                 # Load -1 into $v0
    j p_done                   # Jump to done
    nop                        # Delay slot (educational)

p_not_less:
    beq $t1, $zero, p_equal    # If not (y < x), check if equal
    li $v0, 1                  # Load 1 into $v0 (y < x)
    j p_done                   # Jump to done
    nop                        # Delay slot (educational)

p_equal:
    li $v0, 0                  # Load 0 into $v0 (x == y)

p_done:
    # Restore caller-saved registers if needed (not required here)
    jr $ra                     # Return to caller
    nop                        # Delay slot (educational)