probe:
# ------------------------------------------------------------------
# probe($a0 = const word *A, $a1 = const word *B, $a2 = n)
#   $v0 := number of indices i in [0,n) for which A[i] == B[i]
#   n is 0..16, elements are arbitrary signed 32-bit words
#   (comparison is by bit pattern, so signed/unsigned is irrelevant)
#
#   Clobbers only caller-saved $t0-$t5 and $v0.
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the
#   8-byte-aligned stack and the caller return path are intact.
#   No stack frame is needed: all live values fit in $t registers.
# ------------------------------------------------------------------
        li      $v0, 0                  # count := 0
        move    $t0, $a0                # p := A  (read cursor)
        move    $t1, $a1                # q := B  (read cursor)
        move    $t2, $a2                # k := n  (indices still to test)
        blez    $t2, p_done             # n <= 0 : nothing to compare
        nop                             # branch delay slot

p_loop:
        lw      $t3, 0($t0)             # word A[i]
        lw      $t4, 0($t1)             # word B[i]
        xor     $t5, $t3, $t4           # 0 iff the two words are equal
        sltiu   $t5, $t5, 1             # match flag := ($t5 < 1) -> 1/0
        addu    $v0, $v0, $t5           # count += match flag
        addiu   $t0, $t0, 4             # advance A by one word
        addiu   $t1, $t1, 4             # advance B by one word
        addiu   $t2, $t2, -1            # one fewer index remaining
        bnez    $t2, p_loop             # repeat while indices remain
        nop                             # branch delay slot

p_done:
        jr      $ra                     # return low 32 bits of count
        nop                             # branch delay slot