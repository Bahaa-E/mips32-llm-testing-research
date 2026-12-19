probe:
# ------------------------------------------------------------------
# probe: maximum sum over contiguous subarrays, empty subarray allowed
#   in : $a0 = base address of read-only word array
#        $a1 = element count (0 .. 16), elements in [-1000, 1000]
#   out: $v0 = low 32 bits of the maximum sum (>= 0, empty allowed)
#
#   Kadane scan with the running sum clamped at zero.
#   Only caller-saved registers ($t0-$t4) and $v0 are touched, so
#   $s0-$s7, $fp, $gp and $ra are untouched and no stack frame is
#   created: the 8-byte-aligned stack and the return path are intact.
#   Every control transfer is followed by an explicit nop.
# ------------------------------------------------------------------

    li    $v0, 0              # best = 0  (empty subarray is legal)
    li    $t0, 0              # cur  = 0  (running sum, clamped at 0)
    li    $t1, 0              # i    = 0  (loop index)
    blez  $a1, p_done         # n <= 0 -> answer stays 0
     nop

p_loop:
    sll   $t2, $t1, 2         # byte offset = 4*i
    add   $t3, $a0, $t2       # address of a[i]
    lw    $t4, 0($t3)         # x = a[i]
    add   $t0, $t0, $t4       # cur = cur + x
    bgez  $t0, p_best         # cur >= 0 -> keep the prefix
     nop
    move  $t0, $zero          # cur < 0 -> drop prefix, cur = 0

p_best:
    blez  $t0, p_next         # cur == 0 cannot improve best
     nop
    move  $v0, $t0            # best = cur

p_next:
    addi  $t1, $t1, 1         # i = i + 1
    blt   $t1, $a1, p_loop    # i < n ?
     nop

p_done:
    jr    $ra                 # return to caller
     nop