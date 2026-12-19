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

    # We use a simple O(n^2) approach to count distinct values
    # $s0: outer index i
    # $s1: inner index j
    # $s2: current element
    # $s3: is_duplicate flag
    li      $s0, 0          # i = 0
p_outer:
    lw      $s2, 0($a0)     # load array[i]
    li      $s3, 0          # is_duplicate = false
    
    li      $s1, 0          # j = 0
p_inner:
    beq     $s1, $s0, p_check_dup # if j == i, stop checking
    nop
    
    lw      $s4, 0($a0)     # load array[j]
    beq     $s2, $s4, p_found_dup
    nop
    
    addi    $a0, $a0, 4     # move pointer
    addi    $s1, $s1, 1     # j++
    j       p_inner
    nop

p_found_dup:
    li      $s3, 1          # is_duplicate = true

p_check_dup:
    # Reset pointer to start for next iteration
    subu    $a0, $a0, 4
    sll     $t0, $s1, 2
    subu    $a0, $a0, $t0
    
    bnez    $s3, p_next     # if duplicate, don't increment count
    nop
    addi    $v0, $v0, 1     # count++

p_next:
    addi    $s0, $s0, 1     # i++
    addi    $a0, $a0, 4     # move base pointer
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