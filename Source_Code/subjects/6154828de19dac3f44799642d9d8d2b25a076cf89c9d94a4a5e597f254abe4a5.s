probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2
    sw      $s3, 4($sp)            # Save $s3
    sw      $s4, 0($sp)            # Save $s4

    # Initialize result to 0
    li      $v0, 0                 # $v0 = result = 0

    # Check if array length is less than 2
    slt     $t0, $a1, 2            # $t0 = ($a1 < 2) ? 1 : 0
    beqz    $t0, p_loop_start      # If length >= 2, proceed to loop
    nop                           # Delay slot (nop)

    # Restore registers and return if length < 2
    j       p_exit                 # Jump to exit
    nop                           # Delay slot (nop)

p_loop_start:
    # Outer loop: i from 0 to length-2
    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    addi    $s2, $zero, 0          # $s2 = i = 0

p_outer_loop:
    bge     $s2, $s1, p_exit       # If i >= length, exit
    nop                           # Delay slot (nop)

    # Inner loop: j from i+1 to length-1
    addi    $s3, $s2, 1            # $s3 = j = i + 1

p_inner_loop:
    bge     $s3, $s1, p_outer_next # If j >= length, next i
    nop                           # Delay slot (nop)

    # Calculate a[i] - a[j]
    sll     $t0, $s2, 2            # $t0 = i * 4 (word offset)
    sll     $t1, $s3, 2            # $t1 = j * 4 (word offset)
    lw      $t2, 0($s0, $t0)       # $t2 = a[i]
    lw      $t3, 0($s0, $t1)       # $t3 = a[j]
    sub     $t4, $t2, $t3          # $t4 = a[i] - a[j]

    # Update result if current difference is positive and greater than result
    bltz    $t4, p_inner_next      # If a[i] - a[j] < 0, skip
    nop                           # Delay slot (nop)
    bgt     $v0, $t4, p_inner_next # If result > a[i] - a[j], skip
    nop                           # Delay slot (nop)
    move    $v0, $t4               # Update result = a[i] - a[j]

p_inner_next:
    addi    $s3, $s3, 1            # j++
    j       p_inner_loop           # Repeat inner loop
    nop                           # Delay slot (nop)

p_outer_next:
    addi    $s2, $s2, 1            # i++
    j       p_outer_loop           # Repeat outer loop
    nop                           # Delay slot (nop)

p_exit:
    # Restore saved registers
    lw      $s4, 0($sp)            # Restore $s4
    lw      $s3, 4($sp)            # Restore $s3
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address

    # Deallocate stack space and return
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                           # Delay slot (nop)