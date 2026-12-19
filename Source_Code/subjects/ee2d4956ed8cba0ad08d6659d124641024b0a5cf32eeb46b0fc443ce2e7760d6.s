# =====================================================================
# probe  --  count matching words in two equal-length word arrays
#
#   $a0 = base address of array A   (read-only, 4-byte aligned)
#   $a1 = base address of array B   (read-only, 4-byte aligned)
#   $a2 = common element count n    (0 <= n <= 16)
#
#   returns in $v0 the low 32 bits of
#       #{ i in [0, n) : A[i] == B[i] }        (signed/unsigned
#                                               word equality is the
#                                               same bit comparison)
#
# Register discipline:
#   Only caller-saved temporaries ($t0-$t4) and the return value $v0
#   are used, so $s0-$s7, $fp, $gp and $ra are never disturbed.
#   $sp is never modified, therefore the caller's 8-byte-aligned
#   stack frame is intact on return, and control goes back through
#   the saved $ra.
# =====================================================================
probe:
    li      $v0, 0                        # running match count = 0
    blez    $a2, p_probe_ret              # n <= 0  ->  nothing to scan
    nop                                   # branch delay slot

    move    $t0, $a0                      # $t0 = &A[i]
    move    $t1, $a1                      # $t1 = &B[i]
    move    $t2, $zero                    # $t2 = i

p_probe_loop:                             # i < n
    lw      $t3, 0($t0)                   # A[i]
    lw      $t4, 0($t1)                   # B[i]
    bne     $t3, $t4, p_probe_step        # words differ -> skip count
    nop                                   # branch delay slot

    addiu   $v0, $v0, 1                   # words equal -> count++

p_probe_step:
    addiu   $t0, $t0, 4                   # advance A pointer
    addiu   $t1, $t1, 4                   # advance B pointer
    addiu   $t2, $t2, 1                   # i++
    bne     $t2, $a2, p_probe_loop        # loop while i != n
    nop                                   # branch delay slot

p_probe_ret:
    jr      $ra                           # return count in $v0
    nop                                   # jump delay slot