probe:
    # Save caller-saved registers and set up stack alignment
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2

    # Initialize variables
    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $s2, 0                 # $s2 = max run length (initialize to 0)
    li      $t0, 0                 # $t0 = current run length
    li      $t1, -1                # $t1 = previous value (initialize to invalid)

    # Handle edge case: empty array
    beqz    $s1, p_done            # If length is 0, jump to done
    nop

p_loop:
    # Load current value
    sll     $t2, $s1, 2            # $t2 = offset = index * 4
    addu    $t2, $s0, $t2          # $t2 = address of current element
    lw      $t3, 0($t2)            # $t3 = current value

    # Compare with previous value
    beq     $t3, $t1, p_same       # If current == previous, continue run
    nop
    move    $t0, $t3               # Start new run with current value
    li      $t0, 1                 # Reset current run length to 1
    j       p_update_max
    nop

p_same:
    addiu   $t0, $t0, 1            # Increment current run length

p_update_max:
    slt     $t4, $s2, $t0          # Check if current run > max run
    bnez    $t4, p_update          # If true, update max run
    nop
    j       p_next
    nop

p_update:
    move    $s2, $t0               # Update max run length

p_next:
    addiu   $s1, $s1, -1           # Decrement remaining length
    move    $t1, $t3               # Update previous value
    bnez    $s1, p_loop            # Repeat if more elements
    nop

p_done:
    # Restore saved registers and return
    move    $v0, $s2               # Return max run length in $v0
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop