probe:
# ------------------------------------------------------------------
# probe - lexicographic signed comparison of two equal-length word arrays
#   in:  $a0 = base address of array A (read-only, word aligned)
#        $a1 = base address of array B (read-only, word aligned)
#        $a2 = common element count n, 0 <= n <= 16
#   out: $v0 = -1 if A < B, 0 if A == B, +1 if A > B   (low 32 bits)
#
# Leaf procedure: $sp is never modified (so the 8-byte-aligned stack is
# already intact), $ra is only branched through, and $s0-$s7, $fp, $gp
# are never written.  Only caller-saved temporaries are used.
# ------------------------------------------------------------------
        move    $t0, $a0                 # p_a -> current element of A
        move    $t1, $a1                 # p_b -> current element of B
        move    $t2, $a2                 # p_n -> elements still to scan
        blez    $t2, p_probe_equal       # n == 0 : vacuously equal
        nop

p_probe_loop:
        lw      $t3, 0($t0)              # x = A[i]
        lw      $t4, 0($t1)              # y = B[i]
        blt     $t3, $t4, p_probe_less   # first difference decides
        nop
        bgt     $t3, $t4, p_probe_greater
        nop
        addi    $t0, $t0, 4              # A[i] == B[i] : advance both
        addi    $t1, $t1, 4
        addi    $t2, $t2, -1             # one fewer element left
        bnez    $t2, p_probe_loop        # scan next pair
        nop

p_probe_equal:                           # all pairs matched (or n == 0)
        li      $v0, 0
        jr      $ra
        nop

p_probe_less:                            # A[i] < B[i] at first difference
        li      $v0, -1
        jr      $ra
        nop

p_probe_greater:                         # A[i] > B[i] at first difference
        li      $v0, 1
        jr      $ra
        nop