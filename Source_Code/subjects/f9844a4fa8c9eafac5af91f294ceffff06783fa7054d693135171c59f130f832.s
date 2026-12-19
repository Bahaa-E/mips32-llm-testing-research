probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $v0, 0                 # Initialize result to 0
    li      $s2, 0                 # Initialize current run length to 0

p_loop:
    beqz    $s1, p_end             # If length is 0, end loop
    nop

    lw      $t0, 0($s0)            # Load current element
    addiu   $s0, $s0, 4            # Move to next element
    addi    $s1, $s1, -1           # Decrement length

    beqz    $s2, p_first           # If first element in run, skip comparison
    nop

    slt     $t1, $t0, $t2          # Check if current < previous
    bnez    $t1, p_reset           # If not increasing, reset run
    nop

    addi    $s2, $s2, 1            # Increment run length
    j       p_update_max
    nop

p_first:
    addi    $s2, $s2, 1            # Start new run with length 1

p_update_max:
    slt     $t1, $v0, $s2          # Compare current max with run length
    movn    $v0, $s2, $t1          # Update max if run length is greater
    move    $t2, $t0               # Save current element as previous
    j       p_loop                 # Continue loop
    nop

p_reset:
    move    $s2, $zero             # Reset run length
    move    $t2, $t0               # Save current element as previous
    j       p_loop                 # Continue loop
    nop

p_end:
    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return
    nop