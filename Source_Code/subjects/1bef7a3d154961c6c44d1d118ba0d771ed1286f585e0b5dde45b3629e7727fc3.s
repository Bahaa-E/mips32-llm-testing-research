probe:
# ------------------------------------------------------------------
# probe: length of the longest contiguous strictly increasing run
#   in:  $a0 = base address of a read-only word array
#        $a1 = element count (0..16), elements are signed 32-bit
#   out: $v0 = low 32 bits of the run length (0 for an empty array)
#
# Only caller-saved temporaries ($t0-$t6, $v0) are used, so
# $s0-$s7, $fp, $gp and the 8-byte-aligned $sp are left untouched,
# and $ra is returned unmodified.
# ------------------------------------------------------------------

    li      $v0, 0              # empty array -> result 0
    blez    $a1, p_probe_ret    # nothing to scan
    nop

    li      $v0, 1              # a single element is a run of length 1
    li      $t2, 1              # $t2 = current run length
    move    $t0, $a0            # $t0 = &a[i]
    addi    $t3, $a1, -1        # $t3 = number of adjacent pairs (n-1)
    blez    $t3, p_probe_ret    # n == 1 -> answer already 1
    nop

p_probe_loop:
    lw      $t4, 0($t0)         # a[i]
    lw      $t5, 4($t0)         # a[i+1]
    addi    $t0, $t0, 4         # advance the cursor
    slt     $t6, $t4, $t5       # signed compare: $t6 = (a[i] < a[i+1])
    bne     $t6, $zero, p_probe_inc
    nop
    li      $t2, 1              # not increasing: restart the run at a[i+1]
    j       p_probe_best
    nop
p_probe_inc:
    addi    $t2, $t2, 1         # strictly increasing: extend the run
p_probe_best:
    slt     $t6, $v0, $t2       # signed compare: $t6 = (best < cur)
    beq     $t6, $zero, p_probe_step
    nop
    move    $v0, $t2            # record the new longest run
p_probe_step:
    addi    $t3, $t3, -1        # one pair fewer to examine
    bnez    $t3, p_probe_loop
    nop

p_probe_ret:
    jr      $ra                 # back to the caller
    nop