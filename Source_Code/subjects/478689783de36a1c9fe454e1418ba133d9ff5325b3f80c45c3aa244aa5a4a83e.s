# ------------------------------------------------------------------
# probe : lexicographic signed comparison of two equal-length
#         32-bit word arrays.
#
#   $a0 = base address of array A (read-only)
#   $a1 = base address of array B (read-only)
#   $a2 = common element count, 0 .. 16
#
#   returns $v0 = -1  if A <  B  (first differing element decides)
#                 0   if A == B  (including the empty-array case)
#                 1   if A >  B
#
#   Clobbers only caller-saved temporaries ($t0-$t7, $v0).
#   $s0-$s7, $fp, $gp are never written, $ra is only branched to,
#   and $sp is never modified, so the 8-byte-aligned caller stack
#   frame and the return path are left exactly as they were found.
# ------------------------------------------------------------------
probe:
        move    $t0, $zero           # $t0 = i (element index)
        blez    $a2, p_probe_equal   # n <= 0  ->  arrays are equal
        nop

p_probe_loop:
        sll     $t1, $t0, 2          # $t1 = i * 4  (word offset)
        add     $t2, $a0, $t1        # $t2 = &A[i]
        add     $t3, $a1, $t1        # $t3 = &B[i]
        lw      $t4, 0($t2)          # $t4 = A[i]   (signed word)
        lw      $t5, 0($t3)          # $t5 = B[i]   (signed word)

        slt     $t6, $t4, $t5        # $t6 = 1 if A[i] < B[i]
        beq     $t6, $zero, p_probe_next
        nop
        li      $v0, -1              # A < B decided at index i
        jr      $ra
        nop

p_probe_next:
        slt     $t6, $t5, $t4        # $t6 = 1 if A[i] > B[i]
        beq     $t6, $zero, p_probe_advance
        nop
        li      $v0, 1               # A > B decided at index i
        jr      $ra
        nop

p_probe_advance:
        addi    $t0, $t0, 1          # elements equal so far, i++
        blt     $t0, $a2, p_probe_loop
        nop

p_probe_equal:
        li      $v0, 0               # all n elements equal (or n == 0)
        jr      $ra
        nop