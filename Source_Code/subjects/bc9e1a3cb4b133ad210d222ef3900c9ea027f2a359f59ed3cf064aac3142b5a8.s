probe:
    # Preserve $s registers used for local state
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Initialize count to 0
    li      $s0, 0          # Index i = 0
    
    # Check if length <= 1 (no adjacent pairs possible)
    ble     $a1, 1, p_exit
    nop

p_loop:
    # Calculate address of current element: base + (i * 4)
    sll     $t0, $s0, 2
    addu    $t0, $a0, $t0
    
    # Load current and next elements
    lw      $t1, 0($t0)     # array[i]
    lw      $t2, 4($t0)     # array[i+1]
    
    # Check for strict rise: array[i+1] > array[i]
    slt     $t3, $t1, $t2
    beq     $t3, $zero, p_next
    nop
    
    # Increment count
    addi    $v0, $v0, 1

p_next:
    addi    $s0, $s0, 1     # i++
    addi    $t4, $a1, -1    # length - 1
    blt     $s0, $t4, p_loop
    nop

p_exit:
    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop