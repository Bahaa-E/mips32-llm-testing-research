probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16          # Allocate 16 bytes on stack (2 words)
    sw $ra, 12($sp)             # Save return address
    sw $a0, 8($sp)              # Save argument

    move $t0, $a0               # Copy argument to $t0
    li $v0, 32                  # Initialize result to 32 (default for zero input)
    beqz $t0, p_done            # If $a0 is zero, return 32 immediately
    nop                         # Delay slot (nop after branch)

    li $t1, 1                   # Mask for counting trailing zeros
p_loop:
    and $t2, $t0, $t1           # Check if least significant bit is set
    beqz $t2, p_next            # If not set, continue counting
    nop                         # Delay slot (nop after branch)
    j p_done                    # If set, exit loop
    nop                         # Delay slot (nop after branch)
p_next:
    addi $v0, $v0, -1           # Decrement count of trailing zeros
    sll $t1, $t1, 1             # Shift mask left to check next bit
    bnez $t0, p_loop            # Repeat if $t0 is not zero
    nop                         # Delay slot (nop after branch)

p_done:
    # Restore registers and return
    lw $a0, 8($sp)              # Restore argument (not strictly necessary but for completeness)
    lw $ra, 12($sp)             # Restore return address
    addi $sp, $sp, 16           # Deallocate stack space
    jr $ra                      # Return to caller
    nop                         # Delay slot (nop after jump)