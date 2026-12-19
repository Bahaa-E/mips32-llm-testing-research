probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument x

    # Load argument x into $t0
    lw      $t0, 8($sp)

    # Reverse the bits of x
    li      $t1, 0                 # Initialize result register $v0 to 0
    li      $t2, 32                # Loop counter for 32 bits

p_reverse_loop:
    srl     $t3, $t0, 31           # Extract the MSB of $t0
    sll     $t1, $t1, 1            # Shift result left by 1
    or      $t1, $t1, $t3          # Insert the extracted bit into result
    sll     $t0, $t0, 1            # Shift $t0 left to process next bit
    addi    $t2, $t2, -1           # Decrement loop counter
    bnez    $t2, p_reverse_loop    # Repeat for all 32 bits
    nop

    # Restore registers and return
    lw      $a0, 8($sp)            # Restore argument x (not necessary but for completeness)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    move    $v0, $t1               # Move result into $v0
    jr      $ra                    # Return to caller
    nop