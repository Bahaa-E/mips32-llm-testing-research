# ---------------------------------------------------------------------
# probe : lexicographic signed comparison of two equal-length word arrays
#
#   $a0 = base address of array A (read-only, word aligned)
#   $a1 = base address of array B (read-only, word aligned)
#   $a2 = element count n, 0 <= n <= 16
#
#   $v0 = -1  when A < B   (first differing element of A is smaller)
#   $v0 =  0  when A = B   (all n elements equal, including n = 0)
#   $v0 = +1  when A > B   (first differing element of A is larger)
#
# Only caller-saved temporaries ($t0-$t5) are used, so $s0-$s7, $fp,
# $gp, $sp and the return path through $ra are left untouched.
# No stack frame is created, therefore the 8-byte-aligned $sp is
# restored implicitly.
# ---------------------------------------------------------------------
probe:
        beq     $a2, $zero, p_ret_zero     # n == 0  ->  arrays equal
        nop

        li      $t0, 0                     # i = 0
p_scan:
        sll     $t1, $t0, 2                # byte offset = 4 * i
        add     $t2, $a0, $t1
        lw      $t3, 0($t2)                # x = A[i]
        add     $t4, $a1, $t1
        lw      $t5, 0($t4)                # y = B[i]

        bgt     $t3, $t5, p_ret_one        # x > y  ->  A > B
        nop
        blt     $t3, $t5, p_ret_neg_one    # x < y  ->  A < B
        nop

        addi    $t0, $t0, 1                # elements equal, advance i
        blt     $t0, $a2, p_scan           # loop while i < n
        nop

p_ret_zero:
        li      $v0, 0                     # no differing element found
        jr      $ra
        nop

p_ret_one:
        li      $v0, 1                     # A is lexicographically greater
        jr      $ra
        nop

p_ret_neg_one:
        li      $v0, -1                    # A is lexicographically smaller
        jr      $ra
        nop