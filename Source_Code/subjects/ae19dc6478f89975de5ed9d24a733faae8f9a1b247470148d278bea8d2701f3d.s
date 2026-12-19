.text
probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $fp, 8($sp)            # Save frame pointer
    addiu   $fp, $sp, 16           # Set up new frame pointer

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $v0, 0                 # Initialize max sum to 0
    li      $s2, 0                 # Initialize current sum to 0
    li      $s3, 0                 # Initialize loop counter i = 0

p_loop:
    bge     $s3, $s1, p_end        # If i >= length, exit loop
    nop

    sll     $s4, $s3, 2            # $s4 = i * 4 (byte offset)
    addu    $s4, $s4, $s0          # $s4 = base + i*4 (address of array[i])
    lw      $s5, 0($s4)            # $s5 = array[i]

    add     $s2, $s2, $s5          # Update current sum
    bltz    $s2, p_reset           # If current sum < 0, reset
    nop

    b       p_update               # Otherwise, check if it's a new max
    nop

p_reset:
    move    $s2, $s5               # Reset current sum to current element

p_update:
    bgtz    $s2, p_check_max       # If current sum > 0, check if it's a new max
    nop
    b       p_next                 # Otherwise, proceed to next iteration
    nop

p_check_max:
    bgt     $s2, $v0, p_new_max     # If current sum > max sum, update max
    nop
    b       p_next                 # Otherwise, proceed to next iteration
    nop

p_new_max:
    move    $v0, $s2               # Update max sum

p_next:
    addiu   $s3, $s3, 1            # Increment loop counter i
    b       p_loop                 # Repeat loop
    nop

p_end:
    move    $sp, $fp               # Restore stack pointer
    lw      $fp, 8($sp)            # Restore frame pointer
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop