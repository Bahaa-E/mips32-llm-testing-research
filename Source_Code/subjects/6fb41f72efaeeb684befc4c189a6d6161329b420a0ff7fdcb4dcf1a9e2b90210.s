probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array, $a1 = length, 0 <= len <= 16)
#   returns in $v0 the low 32 bits of the maximum sum over all
#   contiguous subarrays, where the empty subarray is allowed, so the
#   result is always >= 0.
#
# Method: Kadane scan with a non-negative running sum.
#   cur = max(0, cur + A[i]);  best = max(best, cur)
#
# Register use: only caller-saved $v0, $t0-$t3 (plus the read-only
# arguments $a0/$a1).  $s0-$s7, $fp and $gp are never written, no
# stack frame is created, so the caller's 8-byte-aligned stack and
# the $ra return path are left exactly as found.
# ------------------------------------------------------------------

    li      $v0, 0                      # best = 0  (empty subarray)
    li      $t0, 0                      # cur  = 0  (best sum ending at i, >= 0)
    li      $t1, 0                      # i    = 0
    bge     $t1, $a1, p_probe_done      # length 0 -> nothing to scan
    nop

p_probe_loop:
    sll     $t2, $t1, 2                 # byte offset = 4 * i
    add     $t2, $a0, $t2               # address of A[i]
    lw      $t3, 0($t2)                 # x = A[i]   (signed word)
    add     $t0, $t0, $t3               # cur = cur + x
    bgez    $t0, p_probe_keep           # cur < 0 -> discard the prefix
    nop
    move    $t0, $zero                  # cur = 0
p_probe_keep:
    ble     $t0, $v0, p_probe_next      # cur <= best -> no new maximum
    nop
    move    $v0, $t0                    # best = cur
p_probe_next:
    addi    $t1, $t1, 1                 # ++i
    blt     $t1, $a1, p_probe_loop      # while i < length
    nop
    jr      $ra                         # return best in $v0
    nop

p_probe_done:
    jr      $ra                         # empty array: $v0 already 0
    nop