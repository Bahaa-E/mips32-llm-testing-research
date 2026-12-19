probe:
# ---------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   returns in $v0 the length (low 32 bits) of the longest contiguous
#   strictly increasing run; an empty array yields 0.
#   A single element counts as a run of length 1.
#   Clobbers only caller-saved registers plus $s0-$s2 (saved/restored).
# ---------------------------------------------------------------------
        addiu   $sp, $sp, -16          # 16-byte frame keeps $sp 8-byte aligned
        sw      $ra,  12($sp)          # caller return path
        sw      $s0,  8($sp)
        sw      $s1,  4($sp)
        sw      $s2,  0($sp)

        move    $s0, $a0               # base pointer (never written)
        move    $s1, $a1               # element count
        li      $v0, 0                 # default answer: empty -> 0
        blez    $s1, p_ret             # n <= 0 : nothing to scan
        nop

        li      $s2, 1                 # best = 1
        li      $t0, 1                 # cur  = 1
        addiu   $t1, $s0, 4            # $t1 -> &a[i], starting at i = 1
        addiu   $s1, $s1, -1           # remaining comparisons = n - 1
        blez    $s1, p_done            # n == 1 : no comparisons possible
        nop

p_scan:
        lw      $t3, 0($t1)            # a[i]
        lw      $t4, -4($t1)           # a[i-1]
        slt     $t5, $t4, $t3          # signed test: a[i-1] < a[i] ?
        beq     $t5, $zero, p_reset    # not strictly increasing
        nop
        addiu   $t0, $t0, 1            # extend the current run
        j       p_best
        nop
p_reset:
        li      $t0, 1                 # restart the run at a[i]
p_best:
        slt     $t5, $s2, $t0          # cur > best ?
        beq     $t5, $zero, p_next
        nop
        move    $s2, $t0               # new best
p_next:
        addiu   $t1, $t1, 4            # advance to next element
        addiu   $s1, $s1, -1
        bne     $s1, $zero, p_scan
        nop

p_done:
        move    $v0, $s2               # low 32 bits of the result

p_ret:
        lw      $s2, 0($sp)            # restore callee-saved state
        lw      $s1, 4($sp)
        lw      $s0, 8($sp)
        lw      $ra, 12($sp)
        addiu   $sp, $sp, 16           # stack back to 8-byte alignment
        jr      $ra
        nop