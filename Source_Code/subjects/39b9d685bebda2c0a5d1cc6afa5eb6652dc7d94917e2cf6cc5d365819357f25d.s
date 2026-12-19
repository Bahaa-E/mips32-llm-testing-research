probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument x

    # Load argument x into $t0
    lw      $t0, 8($sp)

    # Reverse the bits of x
    li      $t1, 0                 # Initialize result in $t1
    li      $t2, 32                # Loop counter (32 bits)

p_reverse_loop:
    srl     $t3, $t0, 31           # Extract MSB of $t0
    sll     $t1, $t1, 1            # Shift result left by 1
    or      $t1, $t1, $t3          # Insert extracted bit into result
    sll     $t0, $t0, 1            # Shift $t0 left by 1
    addi    $t2, $t2, -1           # Decrement loop counter
    bnez    $t2, p_reverse_loop    # Repeat until all bits processed
    nop

    # Restore return address and argument, deallocate stack
    lw      $a0, 8($sp)            # Restore argument (not needed, but for completeness)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    # Return reversed value in $v0
    move    $v0, $t1
    jr      $ra                    # Return to caller
    nop