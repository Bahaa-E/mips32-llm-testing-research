probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument x

    # Load argument x into $t0
    lw      $t0, 8($sp)

    # Reverse the bits of x
    li      $t1, 0                 # Initialize result register
    li      $t2, 32                # Loop counter (32 bits)

p_reverse_loop:
    beqz    $t2, p_reverse_done    # If counter is 0, exit loop
    nop

    andi    $t3, $t0, 1            # Get LSB of x
    sll     $t3, $t3, 31           # Shift LSB to MSB position
    or      $t1, $t1, $t3          # OR into result

    srl     $t0, $t0, 1            # Shift x right by 1
    addi    $t2, $t2, -1           # Decrement counter
    nop
    b       p_reverse_loop         # Repeat loop
    nop

p_reverse_done:
    # Store result in $v0 and restore registers
    move    $v0, $t1               # Move result to return register

    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop