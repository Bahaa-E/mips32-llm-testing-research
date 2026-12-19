probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    # Edge case: empty array
    blez    $a1, p_ret_zero
     nop

    # Initialize: max_so_far = max_ending_here = a[0]
    lw      $s0, 0($a0)          # max_so_far
    lw      $s1, 0($a0)          # max_ending_here
    li      $s2, 1               # i = 1

p_loop:
    bge     $s2, $a1, p_done
     nop

    sll     $t0, $s2, 2
    add     $t0, $a0, $t0
    lw      $t1, 0($t0)          # t1 = a[i]

    # max_ending_here = max(a[i], max_ending_here + a[i])
    add     $t2, $s1, $t1
    blez    $t2, p_use_elem
     nop
    move    $s1, $t2
    j       p_update_max
     nop
p_use_elem:
    move    $s1, $t1

p_update_max:
    # max_so_far = max(max_so_far, max_ending_here)
    ble     $s0, $s1, p_upd
     nop
    j       p_next
     nop
p_upd:
    move    $s0, $s1

p_next:
    addiu   $s2, $s2, 1
    j       p_loop
     nop

p_done:
    move    $v0, $s0
    j       p_ret
     nop

p_ret_zero:
    li      $v0, 0

p_ret:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
     nop