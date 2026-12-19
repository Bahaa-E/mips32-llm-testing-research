probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_rise
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_rise:
    addiu   $t0, $zero, 1          # t0 = 1 (loop counter)
    add     $t1, $a0, $t0          # t1 = &arr[1]
    add     $t2, $a0, $a1          # t2 = &arr[n]
    addi    $v0, $zero, 0          # v0 = 0 (result)
    beq     $t1, $t2, p_rdone      # if n <= 1, done
    nop
p_rloop:
    lw      $t3, -4($t1)           # t3 = arr[i-1]
    lw      $t4, 0($t1)            # t4 = arr[i]
    slt     $t5, $t3, $t4          # t5 = (arr[i-1] < arr[i])
    add     $v0, $v0, $t5          # v0 += t5
    addiu   $t1, $t1, 4            # advance pointer
    bne     $t1, $t2, p_rloop      # loop if more elements
    nop
p_rdone:
    jr      $ra
    nop