probe:
    # Save caller-saved registers and maintain stack alignment
    addi $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw $ra, 12($sp)             # Save return address
    sw $a0, 8($sp)              # Save argument x

    move $t0, $a0               # t0 = x
    li $t1, 0                   # t1 = k (result)

p_loop:
    sll $t2, $t1, 1             # t2 = 2^k
    slti $t3, $t2, 1            # Check if 2^k < 1 (should never happen for k=0)
    bnez $t3, p_done            # If 2^k < 1, exit loop (should never happen)
    nop

    slt $t3, $t2, $t0           # Check if 2^k < x
    bnez $t3, p_increment       # If 2^k < x, increment k
    nop

    j p_done                    # If 2^k >= x, exit loop
    nop

p_increment:
    addi $t1, $t1, 1            # Increment k
    j p_loop                    # Repeat loop
    nop

p_done:
    move $v0, $t1               # Return k in $v0

    # Restore registers and stack
    lw $a0, 8($sp)              # Restore argument x (not strictly necessary but good practice)
    lw $ra, 12($sp)             # Restore return address
    addi $sp, $sp, 16           # Deallocate stack space

    jr $ra                      # Return to caller
    nop