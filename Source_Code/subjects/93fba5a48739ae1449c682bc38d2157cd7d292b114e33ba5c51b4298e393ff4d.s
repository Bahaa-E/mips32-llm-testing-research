probe:
# ------------------------------------------------------------------
# probe : maximum sum over all contiguous subarrays (empty allowed)
#
#   in : $a0 = base address of a read-only word array
#        $a1 = element count, 0 .. 16
#   out: $v0 = low 32 bits of the maximum sum (>= 0, empty counts as 0)
#
#   Method: Kadane scan.  cur is clamped at 0 after each element, so a
#   negative prefix is discarded; best tracks the largest cur seen and
#   starts at 0 because the empty subarray is permitted.
#   With |x| <= 1000 and n <= 16 the magnitude never exceeds 16000,
#   so no 32-bit overflow is possible.
#
#   Register policy: only caller-saved temporaries ($t0-$t4, $v0) are
#   touched, so $s0-$s7, $fp and $gp are preserved automatically and
#   the caller's 8-byte-aligned stack frame is never disturbed.
#   No stack traffic at all is required, so the return path is a bare
#   jr $ra with an explicit nop in its delay slot.
# ------------------------------------------------------------------

    move    $t0, $a0             # $t0 = cursor walking the array
    move    $t1, $a1             # $t1 = elements still to inspect
    li      $v0, 0               # best = 0  (empty subarray allowed)
    li      $t2, 0               # cur  = 0  (running subarray sum, >= 0)

p_loop:
    beq     $t1, $zero, p_done   # count exhausted -> finish
    nop
    lw      $t3, 0($t0)          # $t3 = array[i]   (read-only load)
    add     $t2, $t2, $t3        # cur = cur + x
    bgez    $t2, p_keep          # cur >= 0 : keep extending the run
    nop
    move    $t2, $zero           # cur < 0  : drop prefix, restart empty
p_keep:
    slt     $t4, $v0, $t2        # $t4 = (best < cur)
    beq     $t4, $zero, p_next   # not better : skip the update
    nop
    move    $v0, $t2             # best = cur
p_next:
    addi    $t0, $t0, 4          # next word (4 bytes per element)
    addi    $t1, $t1, -1         # one fewer element left
    j       p_loop               # iterate
    nop

p_done:
    jr      $ra                  # return with result in $v0
    nop