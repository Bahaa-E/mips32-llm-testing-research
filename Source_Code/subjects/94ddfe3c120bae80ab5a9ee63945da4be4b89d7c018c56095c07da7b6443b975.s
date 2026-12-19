probe:
# ---------------------------------------------------------------------
# int probe(const int *A /*$a0*/, const int *B /*$a1*/, int n /*$a2*/)
#   lexicographic signed compare of A[0..n-1] vs B[0..n-1]
#   $v0 = -1 (A < B), 0 (A == B), +1 (A > B)
#   n in [0,16]; A and B are read-only; $sp is never modified, so the
#   8-byte stack alignment and the caller return path ($ra) stay intact.
#   Only caller-saved temporaries ($t0-$t6) and $v0 are used.
# ---------------------------------------------------------------------
        move    $t0, $zero              # i = 0
        blez    $a2, p_probe_equal      # n == 0  ->  arrays are equal
        nop

p_probe_loop:
        sll     $t3, $t0, 2             # byte offset = 4 * i
        add     $t4, $a0, $t3
        lw      $t1, 0($t4)             # x = A[i]
        add     $t5, $a1, $t3
        lw      $t2, 0($t5)             # y = B[i]

        slt     $t6, $t1, $t2           # signed: x < y ?
        bne     $t6, $zero, p_probe_less
        nop
        slt     $t6, $t2, $t1           # signed: y < x ?
        bne     $t6, $zero, p_probe_greater
        nop

        addi    $t0, $t0, 1             # ++i
        blt     $t0, $a2, p_probe_loop  # i < n ?
        nop

p_probe_equal:                          # all n pairs compared equal
        li      $v0, 0
        j       p_probe_ret
        nop

p_probe_less:                           # first difference had A[i] < B[i]
        li      $v0, -1                 # 0xFFFFFFFF = -1 in low 32 bits
        j       p_probe_ret
        nop

p_probe_greater:                        # first difference had A[i] > B[i]
        li      $v0, 1
        j       p_probe_ret
        nop

p_probe_ret:
        jr      $ra                     # no frame was created: $sp unchanged
        nop