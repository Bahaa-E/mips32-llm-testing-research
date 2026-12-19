probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $v0, 0                 # Initialize result to 0 (default for empty array)
    li      $s2, 0                 # Initialize current run length to 0

p_loop:
    beqz    $s1, p_end             # If length is 0, end loop
    nop

    lw      $t0, 0($s0)            # Load current element
    addiu   $s0, $s0, 4            # Move to next element
    addiu   $s1, $s1, -1           # Decrement length

    beqz    $s2, p_start_new       # If no current run, start a new one
    nop

    slt     $t1, $t0, $t2          # Check if current element < previous element
    bnez    $t1, p_reset_run       # If not increasing, reset run
    nop

    addiu   $s2, $s2, 1            # Increment current run length
    j       p_update_max
    nop

p_start_new:
    move    $t2, $t0               # Start new run with current element
    li      $s2, 1                 # Set current run length to 1
    j       p_update_max
    nop

p_reset_run:
    move    $t2, $t0               # Start new run with current element
    li      $s2, 1                 # Reset current run length to 1

p_update_max:
    slt     $t1, $v0, $s2          # Check if current run is longer than max
    movn    $v0, $s2, $t1          # Update max run length if necessary

    j       p_loop                 # Repeat for next element
    nop

p_end:
    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop