probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    li      $v0, 0          # Initialize count
    li      $t0, 0          # Index i = 0
    li      $t1, 1          # Limit = length - 1
    sub     $t1, $a1, $t1
    blez    $a1, p_done     # If length <= 0, done
    blez    $t1, p_done     # If length == 1, done

p_loop:
    # Load current element A[i]
    sll     $t2, $t0, 2
    addu    $t2, $t2, $a0
    lw      $t3, 0($t2)     # $t3 = A[i]

    # Load next element A[i+1]
    lw      $t4, 4($t2)     # $t4 = A[i+1]

    # Check if either is zero (zero participates in no pair)
    beqz    $t3, p_next
    nop
    beqz    $t4, p_next
    nop

    # Check signs: (A[i] ^ A[i+1]) < 0 if signs are opposite
    xor     $t5, $t3, $t4
    bltz    $t5, p_inc
    nop
    j       p_next
    nop

p_inc:
    addi    $v0, $v0, 1

p_next:
    addi    $t0, $t0, 1
    blt     $t0, $t1, p_loop
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop