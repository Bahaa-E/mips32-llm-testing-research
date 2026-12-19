probe:
# ------------------------------------------------------------------
# probe : maximum sum over all contiguous subarrays, empty allowed
#
#   in  : $a0 = base address of read-only word array
#         $a1 = element count, 0 <= $a1 <= 16
#         elements are signed words in [-1000, 1000]
#   out : $v0 = low 32 bits of the maximum sum (always >= 0,
#               because the empty subarray with sum 0 is allowed)
#
#   clobbers : $t0, $t1, $t2, $t3  (caller-saved only)
#   keeps    : $s0-$s7, $fp, $gp, $ra, and $sp
#              (no stack frame is opened, so the 8-byte alignment
#               of $sp and the caller return path are untouched)
#
#   method   : Kadane scan clamped at zero.  cur = max(0, cur + x),
#              best = max(best, cur).  Worst case magnitude is
#              16 * 1000 = 16000, so no 32-bit overflow is possible.
# ------------------------------------------------------------------
        li      $v0, 0                  # best = 0 (empty subarray)
        li      $t0, 0                  # cur  = 0
        li      $t1, 0                  # i    = 0
        beq     $a1, $zero, p_probe_ret # n == 0 -> result 0
        nop

p_probe_loop:
        sll     $t2, $t1, 2             # byte offset = 4 * i
        add     $t2, $a0, $t2           # address of a[i]
        lw      $t3, 0($t2)             # x = a[i]  (read-only load)
        add     $t0, $t0, $t3           # cur = cur + x
        bgtz    $t0, p_probe_best       # keep cur only while positive
        nop
        move    $t0, $zero              # cur = 0 : restart the run
        j       p_probe_next
        nop

p_probe_best:
        ble     $t0, $v0, p_probe_next  # best = max(best, cur)
        nop
        move    $v0, $t0                # best = cur

p_probe_next:
        addi    $t1, $t1, 1             # ++i
        blt     $t1, $a1, p_probe_loop  # while i < n
        nop

p_probe_ret:
        jr      $ra                     # return to caller
        nop