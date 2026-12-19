probe:
    # Save registers to stack
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    li      $v0, 0          # count = 0
    blez    $a1, p_done     # if length <= 0, return 0
    nop

    # We use a simple O(N^2) approach to count distinct values
    # $s0: outer index i, $s1: inner index j
    li      $s0, 0          # i = 0
p_outer:
    lw      $s2, 0($a0)     # current = array[i]
    
    # Check if current was already counted (is it a duplicate of a previous element?)
    li      $s1, 0          # j = 0
p_inner:
    beq     $s1, $s0, p_is_new
    nop
    lw      $s3, 0($a0)     # array[j]
    beq     $s2, $s3, p_next_i
    nop
    addi    $a0, $a0, 4
    addi    $s1, $s1, 1
    j       p_inner
    nop

p_is_new:
    addi    $v0, $v0, 1
    
p_next_i:
    # Reset array pointer to start for next outer iteration
    subu    $a0, $a0, 4
    mul     $t0, $s1, 4
    subu    $a0, $a0, $t0
    
    addi    $s0, $s0, 1
    addi    $a0, $a0, 4
    blt     $s0, $a1, p_outer
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 32
    jr      $ra
    nop