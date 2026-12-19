probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    # Edge case: length 0
    bne     $a1, $zero, p_init
    nop
    li      $v0, 0
    j       p_ret
    nop

p_init:
    li      $s0, 0          # current_sum
    li      $s1, 0          # best_sum (empty subarray = 0)
    li      $s2, 0          # i (outer index)
    li      $s3, 0          # j (inner index)

p_outer:
    li      $s3, 0          # reset j = 0
    li      $s0, 0          # reset current_sum = 0

p_inner:
    sll     $t0, $s2, 2
    add     $t0, $t0, $a0
    lw      $t1, 0($t0)     # t1 = arr[i]
    add     $s0, $s0, $t1   # current_sum += arr[i]

    # best_sum = max(best_sum, current_sum)
    ble     $s0, $s1, p_skip
    nop
    move    $s1, $s0
p_skip:

    addiu   $s3, $s3, 1
    bne     $s3, $a1, p_inner
    nop

    addiu   $s2, $s2, 1
    bne     $s2, $a1, p_outer
    nop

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