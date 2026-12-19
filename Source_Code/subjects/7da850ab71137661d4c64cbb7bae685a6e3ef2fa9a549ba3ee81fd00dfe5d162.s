probe:
# ---------------------------------------------------------------------
# int probe(const int *a, int n)   ->  1 if a[0..n-1] is signed
#                                      nondecreasing, else 0
#   $a0 = base address (read only)      $a1 = element count (0..16)
#   $v0 = result (low 32 bits)
#
# Only caller-saved temporaries ($t0-$t3) are touched, so $s0-$s7,
# $fp and $gp are preserved automatically.  No stack traffic at all,
# hence $sp keeps its incoming 8-byte alignment, and $ra is used only
# for the return, so the caller return path is intact.
# ---------------------------------------------------------------------

        li      $v0, 1                    # optimistic: assume sorted
        blez    $a1, p_probe_ret          # n <= 0 -> vacuously nondecreasing
        nop                               # delay slot

        move    $t1, $a0                  # $t1 = &a[i]
        lw      $t2, 0($t1)               # $t2 = prev = a[0]
        li      $t0, 1                    # $t0 = i = 1

p_probe_loop:
        addi    $t1, $t1, 4               # advance to &a[i]
        lw      $t3, 0($t1)               # $t3 = cur = a[i]
        blt     $t3, $t2, p_probe_fail    # cur < prev -> not nondecreasing
        nop                               # delay slot

        addi    $t0, $t0, 1               # ++i
        blt     $t0, $a1, p_probe_loop    # while (i < n)
        nop                               # delay slot

p_probe_ret:
        move    $v0, $v0                  # result already in $v0 (1)
        jr      $ra                       # return to caller
        nop                               # delay slot

p_probe_fail:
        li      $v0, 0                    # result = 0
        jr      $ra                       # return to caller
        nop                               # delay slot