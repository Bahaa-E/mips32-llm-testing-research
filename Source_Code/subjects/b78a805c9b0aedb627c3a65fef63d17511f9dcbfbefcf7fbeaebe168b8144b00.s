probe:
    # Preserve $s registers used for logic
    addi    $sp, $sp, -12
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)

    li      $v0, 0          # Initialize count
    ble     $a1, 1, p_exit  # If length < 2, return 0
    
    li      $s0, 0          # Index i = 0
    addi    $s1, $a1, -1    # Loop limit = length - 1

p_loop:
    sll     $t0, $s0, 2     # Offset = i * 4
    add     $t0, $t0, $a0   # Address of array[i]
    lw      $t1, 0($t0)     # $t1 = array[i]
    lw      $t2, 4($t0)     # $t2 = array[i+1]
    
    slt     $t3, $t1, $t2   # If array[i] < array[i+1], $t3 = 1
    beq     $t3, $zero, p_next
    nop
    
    addi    $v0, $v0, 1     # Increment count

p_next:
    addi    $s0, $s0, 1     # i++
    blt     $s0, $s1, p_loop
    nop

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    addi    $sp, $sp, 12
    
    jr      $ra
    nop