probe:
# ------------------------------------------------------------------
# probe : maximum sum over contiguous subarrays (empty subarray allowed)
#
#   in : $a0 = base address of a read-only word array
#        $a1 = element count, 0 <= n <= 16
#   out: $v0 = low 32 bits of the maximum sum (always >= 0)
#
#   clobbers : $t0-$t4 only (caller-saved scratch)
#   preserves: $s0-$s7, $fp, $gp, $sp (untouched, stays 8-byte aligned),
#              $ra (read only, used for the return path)
#
#   Kadane scan: running = max(0, running + x); best = max(best, running)
#   with best initialised to 0 so the empty subarray is included.
# ------------------------------------------------------------------
    move  $t0, $zero        # $t0 = best  (empty subarray gives 0)
    move  $t1, $zero        # $t1 = running sum of the current subarray
    blez  $a1, p_done       # n == 0 -> result is 0
    nop
    move  $t2, $a0          # $t2 = cursor walking through the array
    li    $t3, 1            # $t3 = elements still to visit (1..n)

p_loop:
    lw    $t4, 0($t2)       # $t4 = current element
    add   $t1, $t1, $t4     # extend the running subarray by this element
    bgez  $t1, p_track      # keep it while the sum is non-negative
    nop
    move  $t1, $zero        # negative prefix: restart at the next element
p_track:
    blez  $t1, p_next       # only a positive running sum can beat best
    nop
    move  $t0, $t1          # best = running
p_next:
    addi  $t2, $t2, 4       # advance to the next word
    addi  $t3, $t3, -1      # one element consumed
    bnez  $t3, p_loop       # continue while elements remain
    nop

p_done:
    move  $v0, $t0          # return the low 32 result bits
    jr    $ra               # hand control back to the caller
    nop