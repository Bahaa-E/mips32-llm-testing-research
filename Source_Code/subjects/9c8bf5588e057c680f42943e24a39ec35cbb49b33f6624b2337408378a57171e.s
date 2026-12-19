probe:
# ------------------------------------------------------------------
# probe(a0 = base of word array, a1 = length n, 0 <= n <= 16)
#   returns in v0 the maximum sum over all contiguous subarrays,
#   the empty subarray being allowed (so the result is >= 0).
#   Kadane scan: cur = max(0, cur + x); best = max(best, cur).
#   Uses only caller-saved temporaries plus s0 (saved/restored).
# ------------------------------------------------------------------
    addiu   $sp, $sp, -16        # 16-byte frame keeps 8-byte alignment
    sw      $ra, 12($sp)         # save caller return path
    sw      $s0, 8($sp)          # save s0 (callee-saved)

    li      $s0, 0               # best = 0  (empty subarray)
    li      $t0, 0               # cur  = 0
    li      $t1, 0               # i    = 0
    beq     $a1, $zero, p_done   # n == 0 -> answer 0
    nop

p_loop:
    sll     $t2, $t1, 2          # i * 4
    addu    $t3, $a0, $t2        # &a[i]
    lw      $t4, 0($t3)          # x = a[i]
    addu    $t5, $t0, $t4        # cand = cur + x
    move    $t0, $t5             # cur = cand
    bgez    $t0, p_best          # cand >= 0 -> keep it
    nop
    move    $t0, $zero           # else restart the run at 0

p_best:
    slt     $t6, $s0, $t0        # best < cur ?
    beq     $t6, $zero, p_next   # no -> best unchanged
    nop
    move    $s0, $t0             # best = cur

p_next:
    addiu   $t1, $t1, 1          # ++i
    slt     $t7, $t1, $a1        # i < n ?
    bne     $t7, $zero, p_loop   # more elements -> continue
    nop

p_done:
    move    $v0, $s0             # low 32 bits of the maximum sum
    lw      $s0, 8($sp)          # restore callee-saved
    lw      $ra, 12($sp)         # restore return address
    addiu   $sp, $sp, 16         # restore 8-byte-aligned stack
    jr      $ra
    nop