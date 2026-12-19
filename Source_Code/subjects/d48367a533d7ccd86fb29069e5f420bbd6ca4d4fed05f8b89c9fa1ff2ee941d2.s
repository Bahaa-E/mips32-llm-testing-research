probe:
# ---------------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length, 0..16)
#   returns in $v0 the low 32 bits of the maximum sum over all contiguous
#   subarrays, where the empty subarray (sum 0) is allowed.
#   Elements are signed words in [-1000,1000]; 16 elements => |sum| <= 16000,
#   so no 32-bit overflow is possible.
#
#   Algorithm: Kadane scan with clamping at zero.
#       best = 0 ; cur = 0
#       for each x:  cur = max(cur + x, 0) ; best = max(best, cur)
#
#   Register discipline: only caller-saved temporaries ($t0-$t4, $v0) are used.
#   $sp, $ra, $s0-$s7, $fp and $gp are never written, so the 8-byte-aligned
#   stack and the caller return path are preserved automatically.
#   Every control transfer is followed by an explicit nop.
# ---------------------------------------------------------------------------

    li    $v0, 0                # best = 0 (empty subarray is a legal answer)
    li    $t0, 0                # cur  = 0 (running sum, clamped to >= 0)
    li    $t1, 0                # i    = 0 (loop index)

    beq   $a1, $zero, p_probe_ret
    nop                         # length 0 -> nothing to scan, return 0

p_probe_loop:
    sll   $t2, $t1, 2           # byte offset = 4 * i
    add   $t2, $a0, $t2         # address of a[i]
    lw    $t3, 0($t2)           # x = a[i]   (array is read-only)

    add   $t4, $t0, $t3         # cand = cur + x
    bgez  $t4, p_probe_keep
    nop                         # cand < 0 -> drop the prefix
    move  $t4, $zero            # cur restarts at 0

p_probe_keep:
    move  $t0, $t4              # cur = cand
    blez  $t0, p_probe_next
    nop                         # cur == 0 cannot beat best (best >= 0)
    move  $v0, $t0              # best = cur

p_probe_next:
    addi  $t1, $t1, 1           # i++
    blt   $t1, $a1, p_probe_loop
    nop                         # loop while i < length

p_probe_ret:
    jr    $ra                   # return to caller with result in $v0
    nop                         # $sp, $ra, $s0-$s7, $fp, $gp untouched