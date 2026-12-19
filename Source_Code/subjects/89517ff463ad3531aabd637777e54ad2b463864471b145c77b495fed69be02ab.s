probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $s2, 0                 # $s2 = distinct count
    li      $t0, 0                 # $t0 = index
    li      $t1, 0                 # $t1 = temp for value comparison

p_loop:
    bge     $t0, $s1, p_done       # If index >= length, exit loop
    nop

    sll     $t2, $t0, 2            # $t2 = index * 4 (word offset)
    addu    $t2, $s0, $t2          # $t2 = address of current element
    lw      $t1, 0($t2)            # $t1 = current element value

    move    $t3, $t0               # $t3 = index for inner loop
p_inner:
    bge     $t3, $s1, p_inner_done # If inner index >= length, exit inner loop
    nop

    sll     $t4, $t3, 2            # $t4 = inner index * 4 (word offset)
    addu    $t4, $s0, $t4          # $t4 = address of inner element
    lw      $t5, 0($t4)            # $t5 = inner element value

    beq     $t1, $t5, p_inner_next # If values are equal, skip increment
    nop

    bne     $t3, $t0, p_inner_next # If not comparing with self, check next
    nop

    addiu   $s2, $s2, 1            # Increment distinct count

p_inner_next:
    addiu   $t3, $t3, 1            # Increment inner index
    j       p_inner                # Repeat inner loop
    nop

p_inner_done:
    addiu   $t0, $t0, 1            # Increment outer index
    j       p_loop                 # Repeat outer loop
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