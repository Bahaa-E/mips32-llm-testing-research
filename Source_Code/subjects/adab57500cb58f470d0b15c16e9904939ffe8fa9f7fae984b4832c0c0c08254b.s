probe:
# ------------------------------------------------------------------
# probe($a0 = const int *base, $a1 = int n)  ->  $v0
#   Maximum sum over all contiguous subarrays, empty subarray allowed
#   (so the answer is never below 0).  n is 0..16, elements -1000..1000,
#   so the result fits comfortably in 32 bits.
#   Kadane scan:  cur = max(0, cur + x);  best = max(best, cur).
#   Only caller-saved registers ($t0-$t3, $v0) are used, $sp is never
#   touched, so $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack
#   frame of the caller are preserved automatically.
# ------------------------------------------------------------------
    li    $v0, 0              # best = 0  (empty subarray is allowed)
    li    $t0, 0              # cur  = 0  (running subarray sum)
    li    $t1, 0              # i    = 0  (element index)
    move  $t2, $a0            # p    = base pointer
    blez  $a1, p_done         # n <= 0 -> nothing to scan
    nop
p_loop:
    lw    $t3, 0($t2)         # x = p[i]
    add   $t0, $t0, $t3       # cur = cur + x
    bgez  $t0, p_track        # cur >= 0 -> keep extending the prefix
    nop
    move  $t0, $zero          # cur < 0 -> restart the subarray at 0
p_track:
    blez  $t0, p_step         # cur <= 0 -> cannot beat best
    nop
    move  $v0, $t0            # best = cur
p_step:
    addi  $t1, $t1, 1         # i++
    addi  $t2, $t2, 4         # p += 4 (word elements)
    blt   $t1, $a1, p_loop    # i < n -> next element
    nop
p_done:
    jr    $ra                 # return low 32 bits of the answer in $v0
    nop