# =====================================================================
# probe -- lexicographic signed comparison of two equal-length word arrays
#
#   in :  $a0 = base address of array A (read-only, word aligned)
#         $a1 = base address of array B (read-only, word aligned)
#         $a2 = common element count n, 0 <= n <= 16
#   out:  $v0 = -1  if A <  B   (0xFFFFFFFF)
#               0  if A == B   (0x00000000)
#              +1  if A >  B   (0x00000001)
#
#   clobbers only $t0-$t5 (caller-saved scratch)
#   preserves $s0-$s7, $fp, $gp, $ra and leaves $sp untouched,
#   so the caller's 8-byte-aligned frame and return path are intact.
#   No helpers are needed, hence no $ra save/restore and no stack traffic.
# =====================================================================
probe:
        move    $t0, $a0                      # $t0 = cursor into A
        move    $t1, $a1                      # $t1 = cursor into B
        move    $t2, $a2                      # $t2 = remaining count
        beq     $t2, $zero, p_probe_equal     # n == 0  ->  arrays equal
        nop                                   # delay slot

p_probe_loop:
        lw      $t3, 0($t0)                   # A[i]  (signed word)
        lw      $t4, 0($t1)                   # B[i]  (signed word)

        slt     $t5, $t3, $t4                 # signed: A[i] < B[i] ?
        beq     $t5, $zero, p_probe_notless   # no -> keep scanning
        nop                                   # delay slot

        li      $v0, -1                       # A < B decided at position i
        jr      $ra                           # return to caller
        nop                                   # delay slot

p_probe_notless:
        slt     $t5, $t4, $t3                 # signed: A[i] > B[i] ?
        beq     $t5, $zero, p_probe_next      # no -> elements tie, advance
        nop                                   # delay slot

        li      $v0, 1                        # A > B decided at position i
        jr      $ra                           # return to caller
        nop                                   # delay slot

p_probe_next:
        addi    $t0, $t0, 4                   # next A element
        addi    $t1, $t1, 4                   # next B element
        addi    $t2, $t2, -1                  # one fewer element left
        bne     $t2, $zero, p_probe_loop      # more elements -> compare
        nop                                   # delay slot

p_probe_equal:
        li      $v0, 0                        # all n pairs tied (or n == 0)
        jr      $ra                           # return to caller
        nop                                   # delay slot