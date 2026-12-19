probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 0             # Initialize result count to 0
    li      $s2, 0             # Initialize loop index to 0

p_loop:
    bge     $s2, $s1, p_end    # If index >= length, exit loop
    nop

    slt     $t0, $s2, $s1      # Check if index + 1 is within bounds
    beq     $t0, $zero, p_end  # If not, exit loop
    nop

    sll     $t1, $s2, 2        # Calculate offset for current element
    add     $t1, $s0, $t1      # $t1 = address of current element
    lw      $t2, 0($t1)        # Load current element

    addi    $t3, $s2, 1        # Calculate index of next element
    sll     $t3, $t3, 2        # Calculate offset for next element
    add     $t3, $s0, $t3      # $t3 = address of next element
    lw      $t4, 0($t3)        # Load next element

    slt     $t5, $t2, $t4      # Check if current < next (strict rise)
    beq     $t5, $zero, p_next # If not a strict rise, skip increment
    nop
    addi    $v0, $v0, 1        # Increment result count

p_next:
    addi    $s2, $s2, 1        # Move to next element
    j       p_loop             # Repeat loop
    nop

p_end:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop