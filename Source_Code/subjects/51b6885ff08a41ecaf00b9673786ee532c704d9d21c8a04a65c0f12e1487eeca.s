probe:
    # Preserve $s0-$s7, $fp, $gp
    subu    $sp, $sp, 40
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $fp, 32($sp)
    sw      $gp, 36($sp)

    li      $v0, 0          # count = 0
    ble     $a1, 1, p_done  # if length < 2, return 0
    
    li      $t0, 0          # i = 0
    sub     $t1, $a1, 1     # limit = length - 1

p_loop:
    sll     $t2, $t0, 2     # offset = i * 4
    addu    $t3, $a0, $t2   # addr1 = base + offset
    lw      $t4, 0($t3)     # val1 = array[i]
    lw      $t5, 4($t3)     # val2 = array[i+1]

    # Check if either is zero
    beqz    $t4, p_next
    nop
    beqz    $t5, p_next
    nop

    # Check signs: (val1 ^ val2) < 0
    xor     $t6, $t4, $t5
    bgez    $t6, p_next
    nop

    # If here, signs are opposite
    addi    $v0, $v0, 1

p_next:
    addi    $t0, $t0, 1
    blt     $t0, $t1, p_loop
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
    lw      $fp, 32($sp)
    lw      $gp, 36($sp)
    addu    $sp, $sp, 40
    jr      $ra
    nop