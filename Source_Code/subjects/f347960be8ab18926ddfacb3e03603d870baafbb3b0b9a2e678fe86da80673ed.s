# ---------------------------------------------------------------------------
# probe -- signed nondecreasing test for a read-only word array
#
#   in :  $a0 = base address of word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = 1 if a[0] <= a[1] <= ... <= a[n-1] (signed compare),
#               0 otherwise
#
#   Clobbers only caller-saved $t0-$t4 and $v0.
#   $s0-$s7, $fp, $gp, $sp and $ra are never written, so the 8-byte-aligned
#   stack and the caller return path are left exactly as they were found.
#   No stack frame is needed, hence nothing to restore.
#   Every control transfer is followed by an explicit nop delay filler.
# ---------------------------------------------------------------------------

probe:
        li      $v0, 1                  # assume "nondecreasing"
        blez    $a1, p_ret              # n == 0 -> vacuously true
        nop

        lw      $t0, 0($a0)             # prev = a[0]
        addi    $t1, $a0, 4             # p    = &a[1]
        li      $t2, 1                  # i    = 1

p_loop:
        lw      $t3, 0($t1)             # cur  = a[i]
        bgt     $t0, $t3, p_bad         # signed: prev > cur -> violation
        nop                             # (equal is allowed: nondecreasing)

        addi    $t1, $t1, 4             # advance pointer by one word
        addi    $t2, $t2, 1             # advance index
        bne     $t2, $a1, p_loop        # more elements left?
        nop

p_ret:
        jr      $ra                     # $v0 already holds the result
        nop

p_bad:
        li      $v0, 0                  # strictly decreasing pair found
        jr      $ra
        nop