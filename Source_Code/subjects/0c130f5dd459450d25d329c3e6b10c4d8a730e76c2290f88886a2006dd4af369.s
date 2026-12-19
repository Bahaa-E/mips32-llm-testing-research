probe:                                  # $a0 = word-array base, $a1 = n (0..16)
        li      $v0, 0                  # empty array -> result 0
        blez    $a1, p_ret              # n <= 0 : nothing to scan
        nop
        li      $v0, 1                  # one element is already a run of 1
        li      $t2, 1                  # $t2 = current run length
        move    $t0, $a0                # $t0 -> &a[i]
        addi    $t1, $a1, -1            # $t1 = pairs left to compare (n-1)
p_loop:
        blez    $t1, p_ret              # no more adjacent pairs
        nop
        lw      $t3, 0($t0)             # a[i]
        lw      $t4, 4($t0)             # a[i+1]
        addi    $t0, $t0, 4             # advance pointer
        addi    $t1, $t1, -1            # one pair consumed
        slt     $t5, $t3, $t4           # signed test: a[i] < a[i+1] ?
        beq     $t5, $zero, p_reset     # not strictly increasing
        nop
        addi    $t2, $t2, 1             # extend the current run
        j       p_best
        nop
p_reset:
        li      $t2, 1                  # break: new run starts at a[i+1]
p_best:
        slt     $t5, $v0, $t2           # current run beats best ?
        beq     $t5, $zero, p_loop      # keep old best
        nop
        move    $v0, $t2                # record new best length
        j       p_loop
        nop
p_ret:
        jr      $ra                     # $sp, $s0-$s7, $fp, $gp untouched
        nop