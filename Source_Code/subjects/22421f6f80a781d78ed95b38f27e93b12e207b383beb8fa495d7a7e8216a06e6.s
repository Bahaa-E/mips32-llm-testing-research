probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $fp, 8($sp)            # Save frame pointer
    move    $fp, $sp               # Set frame pointer to current stack pointer
    li      $v0, 0                 # Initialize result to 0
    li      $t0, 0                 # Initialize index i to 0

p_loop:
    bge     $t0, $a1, p_end        # If i >= length, exit loop
    nop                           # Delay slot (not strictly needed but good practice)

    sll     $t1, $t0, 2            # Calculate offset: i * 4
    add     $t2, $a0, $t1          # Calculate address: base + offset
    lw      $a0, 0($t2)            # Load a[i] into $a0
    addi    $a1, $t0, 1            # Load one-based index into $a1
    jal     lowmul                 # Call lowmul
    nop                           # Delay slot (not strictly needed but good practice)

    move    $t3, $v0               # Move lowmul result to $t3
    add     $v0, $v0, $t3          # Accumulate result (mod 2^32 inherent in add)
    addi    $t0, $t0, 1            # Increment index i
    j       p_loop                 # Repeat loop
    nop                           # Delay slot (not strictly needed but good practice)

p_end:
    move    $sp, $fp               # Restore stack pointer
    lw      $fp, 8($sp)            # Restore frame pointer
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                           # Delay slot (not strictly needed but good practice)