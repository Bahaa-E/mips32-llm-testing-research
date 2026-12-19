probe:
        li      $v0, 0                  # result (rise count) = 0
        li      $t0, 1                  # i = 1  (first adjacent pair)
        slt     $t1, $t0, $a1           # i < n ?
        beq     $t1, $zero, p_done      # n == 0 or n == 1 -> no pairs
        nop                             # delay slot

p_loop:
        sll     $t2, $t0, 2             # byte offset = 4 * i
        add     $t3, $a0, $t2           # address of a[i]
        lw      $t4, 0($t3)             # cur  = a[i]
        lw      $t5, -4($t3)            # prev = a[i-1]
        slt     $t6, $t5, $t4           # signed test: prev < cur ?
        add     $v0, $v0, $t6           # count += (1 if strict rise)
        addi    $t0, $t0, 1             # i++
        slt     $t1, $t0, $a1           # i < n ?
        bne     $t1, $zero, p_loop      # more pairs to inspect
        nop                             # delay slot

p_done:
        jr      $ra                     # return to caller
        nop                             # delay slot