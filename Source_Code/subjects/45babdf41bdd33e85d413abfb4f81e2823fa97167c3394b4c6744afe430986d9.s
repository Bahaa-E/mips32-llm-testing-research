probe:
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $v0, 0                 # Initialize max sum to 0
    li      $s2, 0                 # Initialize current sum to 0

p_loop:
    bge     $s1, zero, p_loop_body # If length >= 0, process elements
    j       p_restore              # Otherwise, restore and return
    nop

p_loop_body:
    lw      $t0, 0($s0)            # Load current element
    add     $s2, $s2, $t0          # Update current sum
    slt     $t1, $s2, $v0          # Is current sum < max sum?
    movn    $v0, $s2, $t1          # If yes, update max sum

    addi    $s0, $s0, 4            # Move to next element
    addi    $s1, $s1, -1           # Decrement length
    bnez    $s1, p_loop            # If length > 0, repeat
    nop

    slt     $t1, $v0, $s2          # Is max sum < current sum?
    movn    $v0, $s2, $t1          # If yes, update max sum
    j       p_restore              # Restore and return
    nop

p_restore:
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop