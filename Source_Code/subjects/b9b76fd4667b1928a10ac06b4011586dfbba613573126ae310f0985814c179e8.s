probe:
#-----------------------------------------------------------------------
# probe - maximum sum over contiguous subarrays (empty subarray allowed)
#
# In :  $a0 = base address of read-only word array (never written)
#       $a1 = element count, 0..16
# Out:  $v0 = low 32 bits of the maximum subarray sum (>= 0)
#
# Clobbers only caller-saved temporaries $t0-$t6, so $s0-$s7, $fp and
# $gp are untouched, $sp is never modified (the 8-byte-aligned stack of
# the caller is left exactly as found) and $ra is only branched through.
#
# Kadane's recurrence with the empty subarray folded in:
#       cur  = max(cur + a[i], 0)
#       best = max(best, cur)          with best initialised to 0
#
#   $t0 = best   $t1 = cur   $t2 = i   $t3 = i*4
#   $t4 = &a[i]  $t5 = a[i]  $t6 = cur + a[i]
#-----------------------------------------------------------------------

        li      $t0, 0                  # best = 0 (empty subarray)
        li      $t1, 0                  # cur  = 0
        li      $t2, 0                  # i    = 0
        beq     $a1, $t2, p_probe_done  # n == 0 -> result stays 0
        nop                             # explicit delay-slot filler

p_probe_loop:
        sll     $t3, $t2, 2             # byte offset = i * 4
        addu    $t4, $a0, $t3           # $t4 = &a[i]
        lw      $t5, 0($t4)             # $t5 = a[i]  (read-only load)
        addu    $t6, $t1, $t5           # $t6 = cur + a[i]
        move    $t1, $t6                # cur = cur + a[i]
        bgez    $t1, p_probe_clamp      # cur >= 0 -> keep it
        nop                             # explicit delay-slot filler
        li      $t1, 0                  # cur < 0 -> restart at 0
p_probe_clamp:
        blez    $t1, p_probe_next       # cur <= 0 cannot improve best
        nop                             # explicit delay-slot filler
        move    $t0, $t1                # best = cur

p_probe_next:
        addiu   $t2, $t2, 1             # i++
        bne     $t2, $a1, p_probe_loop  # loop while i != n
        nop                             # explicit delay-slot filler

p_probe_done:
        move    $v0, $t0                # return low 32 result bits
        jr      $ra                     # restore caller return path
        nop                             # explicit delay-slot filler