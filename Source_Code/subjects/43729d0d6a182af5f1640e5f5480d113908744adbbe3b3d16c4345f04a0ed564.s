probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    li      $v0, 0          # k = 0
    li      $s0, 1          # current_power = 1
    
p_loop:
    slt     $t0, $s0, $a0   # if (current_power < x)
    beq     $t0, $zero, p_done
    nop
    
    sll     $s0, $s0, 1     # current_power *= 2
    addi    $v0, $v0, 1     # k++
    j       p_loop
    nop
    
p_done:
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop