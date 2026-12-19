probe:
# ------------------------------------------------------------------
# probe( $a0 = base address of read-only word array,
#        $a1 = length n, 0 <= n <= 16 )
#
# Returns in $v0 the length (element count) of the longest
# contiguous strictly increasing run.  An empty array yields 0.
# A single element counts as a run of length 1.
#
# Only caller-saved temporaries ($t0-$t7, $v0) are used, so
# $s0-$s7, $fp, $gp and the 8-byte-aligned $sp are left untouched.
# $ra is not modified; the return path is a plain jr $ra.
# Every control transfer is followed by an explicit nop.
# ------------------------------------------------------------------

        li      $v0, 0                  # best = 0
        blez    $a1, p_ret              # n == 0 (or negative) -> 0
        nop

        move    $t0, $a0                # t0 = base pointer
        lw      $t1, 0($t0)             # t1 = previous element a[0]
        li      $t2, 1                  # t2 = current run length
        li      $t3, 1                  # t3 = index i = 1

p_loop:
        bge     $t3, $a1, p_end         # i >= n : scan complete
        nop

        sll     $t4, $t3, 2             # byte offset = 4 * i
        add     $t5, $t0, $t4
        lw      $t6, 0($t5)             # t6 = a[i]

        ble     $t6, $t1, p_break       # a[i] <= a[i-1] : run broken
        nop

        addiu   $t2, $t2, 1             # strictly greater : extend run
        move    $t1, $t6
        j       p_next
        nop

p_break:
        move    $t1, $t6                # a[i] becomes the new previous
        li      $t2, 1                  # restart the run at length 1

p_next:
        addiu   $t3, $t3, 1             # i++
        j       p_loop
        nop

p_end:
        ble     $t2, $v0, p_done        # current run not longer than best
        nop
        move    $v0, $t2                # record new best (low 32 bits)

p_done:
p_ret:
        jr      $ra                     # return to caller
        nop