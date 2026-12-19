probe:
        #------------------------------------------------------------------
        # probe -- length of the longest contiguous strictly increasing run
        #
        #   in : $a0 = base address of a read-only word array
        #        $a1 = element count n, 0 <= n <= 16
        #   out: $v0 = low 32 bits of the run length
        #        (n == 0  ->  0 ;  a single element counts as a run of 1)
        #
        #   clobbers only caller-saved: $v0, $a0, $a1, $t0-$t5
        #   preserves $s0-$s7, $fp, $gp, $ra and $sp
        #   (no stack traffic at all, so the 8-byte-aligned $sp and the
        #    caller return path are left exactly as they were found)
        #------------------------------------------------------------------
        li      $v0, 0                # default answer: empty input -> 0
        blez    $a1, p_ret            # n <= 0 : nothing to scan
        nop

        li      $v0, 1                # n >= 1 : one element is a run of 1
        li      $t2, 1                # $t2 = cur, current run length
        move    $t0, $a0              # $t0 = &a[i]
        addi    $t1, $a1, -1          # $t1 = n-1 comparisons remaining

p_loop:
        blez    $t1, p_ret            # all comparisons done
        nop

        lw      $t3, 0($t0)           # $t3 = a[i]
        lw      $t4, 4($t0)           # $t4 = a[i+1]
        slt     $t5, $t3, $t4         # signed: 1 when a[i] < a[i+1]
        beq     $t5, $zero, p_reset   # equal or decreasing -> break the run
        nop

        addi    $t2, $t2, 1           # extend the current run
        j       p_best
        nop

p_reset:
        li      $t2, 1                # run restarts at a[i+1]

p_best:
        slt     $t5, $v0, $t2         # cur > best ?
        beq     $t5, $zero, p_next
        nop
        move    $v0, $t2              # remember the new best length

p_next:
        addi    $t0, $t0, 4           # advance to &a[i+1]
        addi    $t1, $t1, -1          # one comparison fewer
        j       p_loop
        nop

p_ret:
        jr      $ra                   # back to the caller
        nop