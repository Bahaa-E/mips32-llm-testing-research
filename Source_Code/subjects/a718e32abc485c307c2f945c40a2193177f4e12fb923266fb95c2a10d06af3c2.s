probe:
# ------------------------------------------------------------------
# probe(base, n) -> $v0
#   Counts adjacent pairs (a[i], a[i+1]) whose signs are STRICTLY
#   opposite: one element > 0 and the other < 0.
#   A zero element participates in no pair, so (0,x), (x,0) and
#   (0,0) are never counted.
#
#   $a0 : read-only word-array base
#   $a1 : element count, 0..16
#   $v0 : low 32 bits of the result
#
#   Only caller-saved $t0-$t9 are clobbered.  $s0-$s7, $fp, $gp,
#   $sp and $ra are never written, so the 8-byte-aligned stack and
#   the caller return path are preserved by construction.
#   No stack frame is needed (max 15 pairs, no recursion, no calls).
# ------------------------------------------------------------------

    li      $v0, 0                 # count = 0
    li      $t0, 0                 # i = 0
    addi    $t1, $a1, -1           # limit = n-1  (negative when n = 0)

p_probe_loop:
    slt     $t2, $t0, $t1          # continue while i < n-1
    beq     $t2, $zero, p_probe_end
    nop                            # delay slot after branch

    sll     $t2, $t0, 2            # byte offset = 4*i
    add     $t3, $a0, $t2          # $t3 = &a[i]
    lw      $t4, 0($t3)            # $t4 = a[i]
    lw      $t5, 4($t3)            # $t5 = a[i+1]

    slt     $t6, $zero, $t4        # pos_i = (a[i]   > 0)
    slt     $t7, $t4,   $zero      # neg_i = (a[i]   < 0)
    slt     $t8, $zero, $t5        # pos_j = (a[i+1] > 0)
    slt     $t9, $t5,   $zero      # neg_j = (a[i+1] < 0)

    and     $t6, $t6, $t9          # pattern (+ , -)
    and     $t7, $t7, $t8          # pattern (- , +)
    or      $t6, $t6, $t7          # either pattern matched
    add     $v0, $v0, $t6          # count += hit (0 or 1)

    addi    $t0, $t0, 1            # ++i
    j       p_probe_loop
    nop                            # delay slot after jump

p_probe_end:
    jr      $ra                    # return to caller
    nop                            # delay slot after jump