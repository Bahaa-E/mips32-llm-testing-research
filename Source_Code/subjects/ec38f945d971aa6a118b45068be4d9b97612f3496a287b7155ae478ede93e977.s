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
    li      $v0, 0                 # v0 = 0 (result)
    beq     $a1, $t0, p_rise_done  # if length <= 1, no pairs
    nop
    slt     $t1, $t0, $a1          # t1 = (1 < length)
    beq     $t1, $zero, p_rise_done
    nop
    sll     $t2, $a1, 2            # t2 = length * 4 (byte offset)
    add     $t2, $a0, $t2          # t2 = end address
    addiu   $t2, $t2, -4           # t2 = last element address
    lw      $t3, 0($a0)            # t3 = arr[0] (previous)
    addiu   $t4, $a0, 4            # t4 = &arr[1] (current ptr)

p_rise_loop:
    beq     $t4, $t2, p_rise_done  # if current == last, done
    nop
    lw      $t5, 0($t4)            # t5 = arr[i] (current)
    slt     $t6, $t3, $t5          # t6 = (prev < curr) ? 1 : 0
    add     $v0, $v0, $t6          # result += t6
    move    $t3, $t5               # prev = curr
    addiu   $t4, $t4, 4            # advance pointer
    j       p_rise_loop
    nop

p_rise_done:
    jr      $ra
    nop