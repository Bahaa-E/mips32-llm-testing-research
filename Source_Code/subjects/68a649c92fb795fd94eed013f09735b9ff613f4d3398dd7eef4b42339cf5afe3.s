probe:
# ------------------------------------------------------------------
# probe : maximum contiguous-subarray sum, empty subarray allowed
#         (so the answer is never negative).
#   in  : $a0 = base address of word array (read-only here)
#         $a1 = element count, 0 .. 16
#   out : $v0 = low 32 bits of the maximum sum
#   clobbers only caller-saved $t0-$t3; $s0-$s7, $fp, $gp, $sp and
#   $ra are untouched, so the 8-byte-aligned stack and the caller
#   return path are restored by construction.
#   Algorithm: Kadane scan with a floor of zero on the running sum.
# ------------------------------------------------------------------
    li    $v0, 0                # best = 0  (empty subarray is legal)
    li    $t0, 0                # cur  = 0  (running sum, floored at 0)
    blez  $a1, p_ret            # n == 0 -> nothing to scan, return 0
    nop
    move  $t1, $a0              # $t1 = cursor p
    move  $t2, $a1              # $t2 = remaining count

p_loop:
    lw    $t3, 0($t1)           # x = *p
    add   $t0, $t0, $t3         # cur = cur + x
    bgez  $t0, p_keep           # cur >= 0 -> keep it
    nop
    move  $t0, $zero            # cur < 0 -> restart, cur = 0
p_keep:
    ble   $t0, $v0, p_next      # cur <= best -> no update
    nop
    move  $v0, $t0              # best = cur
p_next:
    addi  $t1, $t1, 4           # advance to next word
    addi  $t2, $t2, -1          # one fewer element
    bnez  $t2, p_loop           # loop while elements remain
    nop

p_ret:
    jr    $ra                   # return to caller
    nop