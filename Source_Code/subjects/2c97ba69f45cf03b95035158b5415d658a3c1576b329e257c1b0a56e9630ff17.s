probe:
    # Preserve $s registers used for loop state
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Initialize count
    li      $s0, 0          # Index i = 0
    
    # Check if length < 2 (no pairs possible)
    li      $t0, 2
    blt     $a1, $t0, p_done
    nop

p_loop:
    # Calculate address of current and next element
    sll     $t0, $s0, 2     # i * 4
    addu    $t1, $a0, $t0   # base + i*4
    lw      $t2, 0($t1)     # current = array[i]
    lw      $t3, 4($t1)     # next = array[i+1]

    # Skip if either is zero
    beqz    $t2, p_next
    nop
    beqz    $t3, p_next
    nop

    # Check signs: (t2 ^ t3) < 0 if signs are opposite
    xor     $t4, $t2, $t3
    bgez    $t4, p_next
    nop

    # If here, signs are opposite
    addi    $v0, $v0, 1

p_next:
    addi    $s0, $s0, 1     # i++
    addi    $t5, $a1, -1    # length - 1
    blt     $s0, $t5, p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop