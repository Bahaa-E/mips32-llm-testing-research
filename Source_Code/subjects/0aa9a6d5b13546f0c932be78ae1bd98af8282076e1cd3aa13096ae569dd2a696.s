probe:
    # Preserve registers
    subu    $sp, $sp, 32
    sw      $ra, 28($sp)
    sw      $s0, 24($sp)
    sw      $s1, 20($sp)
    sw      $s2, 16($sp)
    sw      $s3, 12($sp)

    # Initialize
    move    $s0, $a0        # s0 = base address
    move    $s1, $a1        # s1 = length
    li      $s2, 0          # s2 = running sum
    li      $s3, 0          # s3 = current index (0-based)

p_loop:
    beq     $s3, $s1, p_done
    nop

    # Prepare arguments for lowmul
    # $a0 = a[i]
    sll     $t0, $s3, 2     # offset = i * 4
    addu    $t1, $s0, $t0   # address = base + offset
    lw      $a0, 0($t1)     # load a[i]
    
    # $a1 = i + 1
    addi    $a1, $s3, 1     # index + 1

    # Call lowmul
    jal     lowmul
    nop

    # Accumulate result
    addu    $s2, $s2, $v0

    # Increment index
    addi    $s3, $s3, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s2

    # Restore registers
    lw      $s3, 12($sp)
    lw      $s2, 16($sp)
    lw      $s1, 20($sp)
    lw      $s0, 24($sp)
    lw      $ra, 28($sp)
    addu    $sp, $sp, 32
    jr      $ra
    nop