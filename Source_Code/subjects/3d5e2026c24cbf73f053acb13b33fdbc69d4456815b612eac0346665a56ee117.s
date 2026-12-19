probe:
    li      $t0, 0                    # $t0 = running count of strict rises
    li      $t1, 0                    # $t1 = index i
    blez    $a1, p_probe_done         # length 0 (or less) -> no adjacent pairs
    nop

p_probe_loop:
    sub     $t2, $a1, $t1             # $t2 = n - i : elements still available
    slti    $t3, $t2, 2               # $t3 = 1 when fewer than 2 elements remain
    bne     $t3, $zero, p_probe_done  # need a[i] and a[i+1] to compare
    nop

    sll     $t4, $t1, 2               # byte offset of a[i]
    add     $t4, $a0, $t4             # address of a[i]
    lw      $t5, 0($t4)               # a[i]
    lw      $t6, 4($t4)               # a[i+1]
    slt     $t7, $t5, $t6             # signed compare: 1 if a[i] < a[i+1]
    add     $t0, $t0, $t7             # accumulate the rise indicator
    addi    $t1, $t1, 1               # advance to next index
    j       p_probe_loop
    nop

p_probe_done:
    move    $v0, $t0                  # low 32 result bits
    jr      $ra                       # return to caller (no stack frame used)
    nop