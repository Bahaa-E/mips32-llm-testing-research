probe:
# ------------------------------------------------------------------
# probe($a0 = base of signed word array, $a1 = n, 0 <= n <= 16)
#   returns in $v0 the length (in elements) of the longest
#   contiguous strictly increasing run; n == 0 yields 0.
#
# Only caller-saved temporaries ($t0-$t7) and $v0 are touched, so
# $s0-$s7, $fp, $gp, $ra and the 8-byte aligned $sp are preserved
# exactly as the caller left them.  No stack frame is required.
# Signed 32-bit compares are used, so the full element range
# -2147483648 .. 2147483647 is handled correctly.
# ------------------------------------------------------------------
        move    $t0, $a1             # $t0 = n
        li      $v0, 0               # best = 0 (empty answer)
        li      $t2, 0               # cur  = 0
        blez    $t0, p_probe_ret     # n <= 0 -> nothing to scan
        nop

        li      $v0, 1               # best = 1 (one element is a run)
        li      $t2, 1               # cur  = 1
        li      $t1, 1               # i    = 1
        addiu   $t3, $a0, 4          # $t3 -> &a[i-1]

p_probe_loop:
        lw      $t4, 0($t3)          # $t4 = a[i-1]
        lw      $t5, 4($t3)          # $t5 = a[i]
        slt     $t6, $t4, $t5        # signed: a[i-1] < a[i] ?
        beq     $t6, $zero, p_probe_break
        nop
        addiu   $t2, $t2, 1          # strictly increasing: extend run
        j       p_probe_track
        nop

p_probe_break:
        li      $t2, 1               # not increasing: restart run at a[i]

p_probe_track:
        slt     $t6, $v0, $t2        # best < cur ?
        beq     $t6, $zero, p_probe_next
        nop
        move    $v0, $t2             # best = cur

p_probe_next:
        addiu   $t1, $t1, 1          # i++
        addiu   $t3, $t3, 4          # $t3 -> &a[i]
        bne     $t1, $t0, p_probe_loop
        nop

p_probe_ret:
        jr      $ra                  # return to caller, $ra untouched
        nop