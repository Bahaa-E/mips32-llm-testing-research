probe:
# -----------------------------------------------------------------------
# probe : maximum sum over contiguous subarrays, empty subarray allowed
#
#   in   $a0 = address of read-only word array a[0..n-1]
#   in   $a1 = n, 0 <= n <= 16, each element in [-1000, 1000]
#   out  $v0 = low 32 bits of the answer (always >= 0, empty counts as 0)
#
#   Kadane scan with a zero floor:
#       cur  = max(0, cur + x)
#       best = max(best, cur)
#
#   Register policy: only caller-saved $v0 and $t0-$t5 are written.
#   $s0-$s7, $fp, $gp, $ra and $sp are never touched, so the caller's
#   8-byte-aligned stack frame and the return path are left exactly as
#   they were found (no frame is created, hence nothing to restore).
#   Every control transfer is followed by an explicit nop delay slot.
# -----------------------------------------------------------------------
        move    $v0, $zero            # best = 0  (empty subarray allowed)
        move    $t1, $zero            # cur  = 0
        move    $t2, $a1              # k    = remaining element count
        move    $t3, $a0              # p    = &a[0]
        beq     $t2, $zero, p_done    # n == 0 -> answer stays 0
        nop

p_loop:
        lw      $t4, 0($t3)           # x = *p
        add     $t5, $t1, $t4         # cand = cur + x
        bgez    $t5, p_keep           # cand >= 0 -> keep it
        nop
        move    $t5, $zero            # cand <  0 -> restart the run at 0
p_keep:
        move    $t1, $t5              # cur = max(0, cur + x)
        sub     $t0, $v0, $t1         # best - cur
        bgez    $t0, p_next           # best >= cur -> keep best
        nop
        move    $v0, $t1              # best = cur
p_next:
        addi    $t3, $t3, 4           # advance word pointer
        addi    $t2, $t2, -1          # k--
        bnez    $t2, p_loop           # more elements left?
        nop

p_done:
        jr      $ra                   # return, result in $v0
        nop