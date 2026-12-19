.text

probe:
    # Save caller-saved registers and maintain stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    # Initialize sum to 0
    li      $s0, 0                 # $s0 = sum = 0

    # Check if length is 0
    beqz    $a1, p_done            # If length is 0, jump to done
    nop

p_loop:
    # Load array element into $t0
    sll     $t1, $a1, 2            # $t1 = length * 4 (byte offset)
    subu    $t1, $t1, $a1          # $t1 = (length - 1) * 4
    add     $t1, $t1, $a0          # $t1 = base + (length - 1) * 4
    lw      $t0, 0($t1)            # Load array element into $t0

    # Add element to sum
    addu    $s0, $s0, $t0          # sum += array[i]

    # Decrement length and check for completion
    addi    $a1, $a1, -1           # length--
    bnez    $a1, p_loop            # If length != 0, continue loop
    nop

p_done:
    # Return sum in $v0
    move    $v0, $s0               # $v0 = sum

    # Restore saved registers and return
    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop