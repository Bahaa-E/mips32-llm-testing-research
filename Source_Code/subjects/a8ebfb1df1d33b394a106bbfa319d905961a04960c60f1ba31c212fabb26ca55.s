probe:
    # Save caller-saved registers and maintain stack alignment
    addi $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw $ra, 12($sp)             # Save return address
    sw $a0, 8($sp)              # Save argument x

    move $t0, $a0               # t0 = x
    li $t1, 0                   # t1 = k (result)

p_loop:
    sll $t2, $t1, 1             # t2 = 2^k
    slt $t3, $t2, $t0           # t3 = (2^k < x) ? 1 : 0
    bnez $t3, p_inc             # If 2^k < x, increment k
    j p_done                    # Otherwise, done

p_inc:
    addi $t1, $t1, 1            # Increment k
    j p_loop                    # Repeat loop
    nop                         # Delay slot (filled by branch)

p_done:
    move $v0, $t1               # Return k in v0

    # Restore registers and stack
    lw $a0, 8($sp)              # Restore argument x (not strictly necessary but good practice)
    lw $ra, 12($sp)             # Restore return address
    addi $sp, $sp, 16           # Deallocate stack space

    jr $ra                      # Return to caller
    nop                         # Delay slot (filled by jr)