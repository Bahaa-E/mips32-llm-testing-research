probe:
        # Entry: $a0 = base of A, $a1 = base of B, $a2 = N (0..16)
        # No callee-saved register ($s0-$s7, $fp, $gp) is written and no
        # stack frame is required, so $sp keeps its 8-byte alignment and
        # $ra is left intact for the caller's return path.

        li      $t0, 0                  # $t0 = i  (element index)
        li      $t1, 0                  # $t1 = lexicographic result so far

p_probe_loop:
        beq     $t0, $a2, p_probe_done  # i == N  ->  all elements equal
        nop
        sll     $t2, $t0, 2             # $t2 = 4*i  (byte offset)
        add     $t3, $a0, $t2
        lw      $t4, 0($t3)             # $t4 = A[i]
        add     $t5, $a1, $t2
        lw      $t6, 0($t5)             # $t6 = B[i]

        slt     $t7, $t4, $t6           # signed test: A[i] < B[i] ?
        beq     $t7, $zero, p_probe_gt
        nop
        li      $t1, -1                 # A < B  ->  result -1
        j       p_probe_done
        nop

p_probe_gt:
        slt     $t7, $t6, $t4           # signed test: B[i] < A[i] ?
        beq     $t7, $zero, p_probe_next
        nop
        li      $t1, 1                  # A > B  ->  result +1
        j       p_probe_done
        nop

p_probe_next:
        addi    $t0, $t0, 1             # A[i] == B[i]  ->  advance index
        j       p_probe_loop
        nop

p_probe_done:
        move    $v0, $t1                # low 32 bits of -1, 0 or 1
        jr      $ra                     # return to caller
        nop