probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 0             # Initialize result to 0 (handles empty array)
    li      $s2, 0             # Initialize max run length to 0

p_loop:
    beqz    $s1, p_end         # If length is 0, exit loop
    nop

    lw      $t0, 0($s0)        # Load first element of current run
    li      $t1, 1             # Initialize current run length to 1
    li      $t2, 0             # Initialize previous element

p_inner:
    beq     $t1, $s1, p_check  # If run length equals remaining length, check
    nop

    lw      $t3, 4($s0)        # Load next element
    slt     $t4, $t3, $t0      # Check if next element < current element
    bnez    $t4, p_check       # If not strictly increasing, check max
    nop

    addi    $t1, $t1, 1        # Increment run length
    addi    $s0, $s0, 4        # Move to next element
    move    $t0, $t3           # Update current element
    b       p_inner            # Repeat inner loop
    nop

p_check:
    slt     $t4, $t1, $s2      # Check if current run length < max run length
    bnez    $t4, p_update      # If not greater, update max
    nop

    move    $s2, $t1           # Update max run length

p_update:
    subu    $s1, $s1, $t1      # Subtract run length from remaining length
    add     $s0, $s0, $t1, sll $t1, 2 # Move to next potential run start
    b       p_loop             # Repeat outer loop
    nop

p_end:
    move    $v0, $s2           # Return max run length

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop