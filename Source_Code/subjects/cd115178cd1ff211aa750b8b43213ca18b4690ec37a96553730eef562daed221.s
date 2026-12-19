probe:
        addiu   $sp, $sp, -8              # open an 8-byte aligned frame
        sw      $ra, 4($sp)               # save the caller return path
        or      $t0, $a0, $zero           # t0 = p, walks array A
        or      $t1, $a1, $zero           # t1 = q, walks array B
        or      $t2, $a2, $zero           # t2 = n, words still to compare
        beq     $t2, $zero, p_probe_zero  # n == 0 : arrays are equal
        nop
p_probe_loop:
        lw      $t3, 0($t0)               # a = A[i]  (read-only word)
        lw      $t4, 0($t1)               # b = B[i]  (read-only word)
        slt     $t5, $t3, $t4             # signed test: a < b ?
        bne     $t5, $zero, p_probe_less  # yes : A is lexicographically smaller
        nop
        slt     $t5, $t4, $t3             # signed test: a > b ?
        bne     $t5, $zero, p_probe_greater   # yes : A is lexicographically larger
        nop
        addiu   $t0, $t0, 4               # advance to next word of A
        addiu   $t1, $t1, 4               # advance to next word of B
        addiu   $t2, $t2, -1              # one fewer element remaining
        bne     $t2, $zero, p_probe_loop  # elements tie so far, keep going
        nop
p_probe_zero:
        addiu   $v0, $zero, 0             # result 0 : arrays are equal
        j       p_probe_out
        nop
p_probe_less:
        addiu   $v0, $zero, -1            # result -1 : A < B
        j       p_probe_out
        nop
p_probe_greater:
        addiu   $v0, $zero, 1             # result 1 : A > B
p_probe_out:
        lw      $ra, 4($sp)               # restore the caller return path
        addiu   $sp, $sp, 8               # restore the 8-byte aligned stack
        jr      $ra
        nop