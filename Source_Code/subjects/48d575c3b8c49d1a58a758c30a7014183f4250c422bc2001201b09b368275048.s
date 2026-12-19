probe:
# ------------------------------------------------------------------
# probe($a0 = base, $a1 = len)  ->  $v0 = low 32 bits of the length
# of the longest contiguous strictly increasing run.
#
# len is 0..16, elements are signed 32-bit words.
# An empty array yields 0; a single element yields 1.
#
# Register usage: only $v0 and $t0-$t6 (all caller-saved scratch).
# $s0-$s7, $fp, $gp and $ra are never written, and no stack slot is
# ever touched, so the 8-byte aligned $sp and the caller return path
# are restored automatically by the final jr $ra.
# ------------------------------------------------------------------

        li      $v0, 0                    # best = 0  (empty answer)
        blez    $a1, p_done               # len == 0 -> nothing to scan
        nop

        li      $t2, 1                    # cur = 1 (one element is a run)
        move    $t0, $a0                  # $t0 -> element i
        addi    $t1, $a1, -1              # $t1 = number of pairs left (n-1)
        blez    $t1, p_best               # n == 1: no pair exists, keep cur
        nop

p_pair:                                   # ---- compare a[i] with a[i+1] ----
        lw      $t3, 0($t0)               # a[i]
        lw      $t4, 4($t0)               # a[i+1] (guaranteed in bounds)
        slt     $t5, $t3, $t4             # signed test: a[i] < a[i+1] ?
        beq     $t5, $zero, p_break       # equal or decreasing -> run ends
        nop

        addi    $t2, $t2, 1               # extend the current run
        addi    $t0, $t0, 4               # advance one word
        addi    $t1, $t1, -1              # one fewer pair to test
        bne     $t1, $zero, p_pair        # more pairs remain ?
        nop

p_best:                                   # ---- best = max(best, cur) ----
        slt     $t6, $v0, $t2             # best < cur ?
        beq     $t6, $zero, p_done        # no, current best already stands
        nop
        move    $v0, $t2                  # adopt the longer run

p_break:
p_done:
        jr      $ra                       # caller return path
        nop