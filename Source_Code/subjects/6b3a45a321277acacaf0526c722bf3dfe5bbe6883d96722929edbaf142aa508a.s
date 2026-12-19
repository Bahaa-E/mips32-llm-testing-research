probe:
    # Preserve $s registers used for loop state
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Initialize count
    ble     $a1, 1, p_done  # If length < 2, no pairs possible
    
    li      $s0, 0          # Index i = 0
    subu    $s1, $a1, 1     # Limit = length - 1

p_loop:
    sll     $t0, $s0, 2     # Offset = i * 4
    addu    $t0, $t0, $a0   # Address of current
    lw      $t1, 0($t0)     # Load A[i]
    lw      $t2, 4($t0)     # Load A[i+1]

    # Check if either is zero (zero participates in no pair)
    beq     $t1, $zero, p_next
    nop
    beq     $t2, $zero, p_next
    nop

    # Check signs: (A[i] ^ A[i+1]) < 0 if signs are opposite
    xor     $t3, $t1, $t2
    bgez    $t3, p_next
    nop

    # Signs are opposite, increment count
    addiu   $v0, $v0, 1

p_next:
    addiu   $s0, $s0, 1
    blt     $s0, $s1, p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop