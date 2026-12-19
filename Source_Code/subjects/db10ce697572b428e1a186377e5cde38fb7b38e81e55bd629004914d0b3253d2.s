probe:
    # Preserve $s0-$s7 on the stack
    subu    $sp, $sp, 36        # 9 registers * 4 bytes = 36, align to 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)        # Save return address

    li      $v0, 0              # Initialize counter
    ble     $a1, 1, p_exit      # If length <= 1, no adjacent pairs exist

    li      $t0, 0              # Index i = 0
    sub     $t1, $a1, 1         # Loop limit = length - 1

p_loop:
    sll     $t2, $t0, 2         # Offset = i * 4
    addu    $t3, $a0, $t2       # Address of A[i]
    lw      $t4, 0($t3)         # Load A[i]
    lw      $t5, 4($t3)         # Load A[i+1]

    slt     $t6, $t4, $t5       # If A[i] < A[i+1], $t6 = 1
    beq     $t6, $zero, p_next  # If not a strict rise, skip increment
    nop

    addi    $v0, $v0, 1         # Increment counter

p_next:
    addi    $t0, $t0, 1         # i++
    blt     $t0, $t1, p_loop    # Continue if i < length - 1
    nop

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra                 # Return
    nop