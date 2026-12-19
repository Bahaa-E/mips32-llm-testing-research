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
    beq     $t1, $t2, p_done       # if n <= 1, no pairs
    nop
    add     $t3, $zero, $zero      # t3 = count
    lw      $t4, 0($a0)            # t4 = arr[0] (prev)

p_loop:
    beq     $t1, $t2, p_done       # end of array
    nop
    lw      $t5, 0($t1)            # t5 = arr[i] (curr)
    slt     $t6, $t4, $t5          # t6 = 1 if prev < curr (strict rise)
    add     $t3, $t3, $t6          # count += t6
    move    $t4, $t5               # prev = curr
    addiu   $t1, $t1, 4            # advance pointer
    j       p_loop
    nop

p_done:
    move    $v0, $t3               # return count
    jr      $ra
    nop