probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $s2, 0                 # $s2 = distinct count
    li      $t0, 0                 # $t0 = index
    li      $t1, 0                 # $t1 = temporary value
    li      $t2, 0                 # $t2 = mask for checking duplicates

p_loop:
    bge     $t0, $s1, p_done       # If index >= length, exit loop
    nop

    sll     $t3, $t0, 2            # $t3 = index * 4 (word offset)
    addu    $t3, $s0, $t3          # $t3 = address of current element
    lw      $t1, 0($t3)            # $t1 = current element value

    andi    $t4, $t2, 1            # Check if value already seen (LSB of mask)
    bnez    $t4, p_next            # If already seen, skip counting
    nop

    addiu   $s2, $s2, 1            # Increment distinct count
    sll     $t4, $t1, 1            # Shift value left to set its bit in mask
    addu    $t2, $t2, $t4          # Update mask to mark value as seen

p_next:
    addiu   $t0, $t0, 1            # Increment index
    j       p_loop                 # Repeat loop
    nop

p_done:
    move    $v0, $s2               # Return distinct count in $v0

    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop