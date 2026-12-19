probe:
        li      $v0, 0                  # result (match count) = 0
        li      $t0, 0                  # index i = 0
        blez    $a2, p_probe_ret        # length 0 (or invalid) -> return 0
        nop                             # delay-slot filler

p_probe_loop:
        sll     $t1, $t0, 2             # byte offset = 4 * i
        add     $t2, $a0, $t1           # address of A[i]
        add     $t3, $a1, $t1           # address of B[i]
        lw      $t4, 0($t2)             # A[i]
        lw      $t5, 0($t3)             # B[i]
        bne     $t4, $t5, p_probe_next  # words differ -> no count
        nop                             # delay-slot filler
        addi    $v0, $v0, 1             # words equal -> count++

p_probe_next:
        addi    $t0, $t0, 1             # i++
        bne     $t0, $a2, p_probe_loop  # while i < n
        nop                             # delay-slot filler

p_probe_ret:
        jr      $ra                     # return low 32 bits of count in $v0
        nop                             # delay-slot filler