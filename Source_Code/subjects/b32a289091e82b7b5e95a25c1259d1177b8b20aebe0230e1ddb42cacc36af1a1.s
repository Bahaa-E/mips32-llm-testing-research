probe:
# ------------------------------------------------------------------
# probe : maximum sum over contiguous subarrays, empty subarray allowed
#         (so the result is never negative)
#   in  : $a0 = base address of word array (read only)
#         $a1 = length, 0 .. 16
#   out : $v0 = low 32 bits of the maximum sum
#   side effects: none.  Only caller-saved temporaries ($t0-$t4) are
#         used, so $s0-$s7, $fp, $gp, $sp and $ra are left untouched
#         and the 8-byte-aligned stack / return path is preserved.
#   method: Kadane scan with restart-at-zero (empty prefix allowed)
# ------------------------------------------------------------------
    li      $v0, 0                  # best = 0  (empty subarray baseline)
    li      $t0, 0                  # cur  = 0  (running subarray sum)
    beqz    $a1, p_probe_ret        # length 0 -> answer is 0
    nop
    sll     $t2, $a1, 2             # $t2 = 4 * length (byte size)
    add     $t2, $a0, $t2           # $t2 = one-past-last element address
p_probe_loop:
    lw      $t3, 0($a0)             # $t3 = A[i]   (array is read only)
    add     $t4, $t0, $t3           # $t4 = cur + A[i]
    blez    $t4, p_probe_zero       # extending is not profitable -> restart
    nop
    move    $t0, $t4                # cur = cur + A[i]
    j       p_probe_best
    nop
p_probe_zero:
    li      $t0, 0                  # cur = 0 (drop the empty prefix)
p_probe_best:
    ble     $t0, $v0, p_probe_next  # cur <= best -> keep best
    nop
    move    $v0, $t0                # best = cur
p_probe_next:
    addi    $a0, $a0, 4             # advance to next element
    bne     $a0, $t2, p_probe_loop  # repeat until end of array
    nop
p_probe_ret:
    jr      $ra                     # return low 32 bits in $v0
    nop