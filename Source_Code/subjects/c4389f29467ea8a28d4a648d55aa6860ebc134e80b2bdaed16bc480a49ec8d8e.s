probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $fp, 8($sp)        # Save frame pointer
    move    $fp, $sp           # Set frame pointer to current stack pointer

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 0             # Initialize max sum to 0
    li      $s2, 0             # Initialize current sum to 0

p_loop:
    bge     $s1, zero, p_start # If length >= 0, start processing
    j       p_end              # Otherwise, end procedure
    nop

p_start:
    lw      $t0, 0($s0)        # Load current element
    add     $s2, $s2, $t0      # Update current sum
    slt     $t1, $s2, $v0      # Is current sum < max sum?
    movn    $v0, $s2, $t1      # If yes, update max sum

    addi    $s0, $s0, 4        # Move to next element
    addi    $s1, $s1, -1       # Decrement length
    bnez    $s1, p_loop        # Repeat if length > 0
    nop

p_end:
    move    $sp, $fp           # Restore stack pointer
    lw      $fp, 8($sp)        # Restore frame pointer
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop