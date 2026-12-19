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

    # Use $s0 for count, $s1 for outer index i, $s2 for inner index j
    move    $s0, $zero      # count = 0
    move    $s1, $zero      # i = 0

p_outer:
    lw      $t0, 0($a0)     # val = array[i]
    
    # Check if val was already counted (is it a duplicate?)
    move    $s2, $zero      # j = 0
p_inner:
    beq     $s2, $s1, p_is_unique
    nop
    
    # Load array[j]
    sll     $t2, $s2, 2
    addu    $t3, $a0, $t2
    lw      $t4, 0($t3)
    
    beq     $t0, $t4, p_next_i # Found duplicate, skip increment
    nop
    
    addiu   $s2, $s2, 1
    j       p_inner
    nop

p_is_unique:
    addiu   $s0, $s0, 1

p_next_i:
    addiu   $s1, $s1, 1
    addiu   $a0, $a0, 4
    blt     $s1, $a1, p_outer
    nop

    move    $v0, $s0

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