probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2
    nop

    # Initialize max_diff to 0
    li      $s0, 0                 # $s0 = max_diff = 0

    # Check if array length is less than 2
    slt     $t0, $a1, 2            # $t0 = ($a1 < 2) ? 1 : 0
    beqz    $t0, p_outer_loop      # If length >= 2, proceed to outer loop
    nop
    j       p_restore              # Otherwise, return 0
    nop

p_outer_loop:
    # Outer loop: i from 0 to length-2
    move    $s1, $a0               # $s1 = base address
    li      $s2, 0                 # $s2 = i = 0

p_outer_loop_start:
    slt     $t0, $s2, $a1          # $t0 = ($s2 < $a1) ? 1 : 0
    bgez    $t0, p_inner_loop      # If i < length, proceed to inner loop
    nop
    j       p_restore              # Otherwise, exit
    nop

p_inner_loop:
    # Inner loop: j from i+1 to length-1
    addi    $s3, $s2, 1            # $s3 = j = i + 1

p_inner_loop_start:
    slt     $t0, $s3, $a1          # $t0 = ($s3 < $a1) ? 1 : 0
    bgez    $t0, p_compute_diff    # If j < length, compute difference
    nop
    addi    $s2, $s2, 1            # Increment i
    j       p_outer_loop_start     # Repeat outer loop
    nop

p_compute_diff:
    # Compute a[i] - a[j]
    sll     $t1, $s2, 2            # $t1 = i * 4
    sll     $t2, $s3, 2            # $t2 = j * 4
    addu    $t1, $s1, $t1          # $t1 = &a[i]
    addu    $t2, $s1, $t2          # $t2 = &a[j]
    lw      $t3, 0($t1)            # $t3 = a[i]
    lw      $t4, 0($t2)            # $t4 = a[j]
    sub     $t5, $t3, $t4          # $t5 = a[i] - a[j]

    # Update max_diff if current diff is positive and larger
    bltz    $t5, p_next_j          # If diff < 0, skip update
    nop
    slt     $t6, $s0, $t5          # $t6 = ($s0 < $t5) ? 1 : 0
    beqz    $t6, p_next_j          # If max_diff >= diff, skip update
    nop
    move    $s0, $t5               # Update max_diff

p_next_j:
    addi    $s3, $s3, 1            # Increment j
    j       p_inner_loop_start     # Repeat inner loop
    nop

p_restore:
    # Restore saved registers and return
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    move    $v0, $s0               # Return max_diff in $v0
    jr      $ra                    # Return to caller
    nop