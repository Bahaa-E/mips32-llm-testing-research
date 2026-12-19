probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    # Handle length 0: return 0
    bne     $a1, $zero, p_init
    nop
    li      $v0, 0
    j       p_ret
    nop

p_init:
    # $s0 = current_sum, $s1 = best_sum, $s2 = index, $s3 = length
    li      $s0, 0
    li      $s1, -2000          # minimum possible sum: 16 * (-1000) = -16000
                                # but use safe lower bound; actually use -16000
    li      $s1, -16000
    li      $s2, 0

p_loop:
    # Load array[$s2]
    sll     $t0, $s2, 2
    addu    $t1, $a0, $t0
    lw      $t2, 0($t1)

    # current_sum = max(array[i], current_sum + array[i])
    addu    $t3, $s0, $t2       # t3 = current_sum + array[i]
    move    $t4, $t2            # t4 = array[i]
    ble     $t3, $t4, p_take_elem
    nop
    move    $t4, $t3            # t4 = current_sum + array[i] (larger)
p_take_elem:
    move    $s0, $t4            # current_sum = t4

    # best_sum = max(best_sum, current_sum)
    ble     $s1, $s0, p_update_best
    nop
    move    $s1, $s0
p_update_best:

    # Increment index and loop
    addiu   $s2, $s2, 1
    blt     $s2, $a1, p_loop
    nop

    # Return best_sum
    move    $v0, $s1

p_ret:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop