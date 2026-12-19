probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array, $a1 = length, 0..16)
#   returns in $v0 the length (low 32 bits) of the longest
#   contiguous strictly increasing run of signed elements.
#   An empty array (length 0) yields 0.
# Only caller-saved temporaries ($t0-$t7, $v0) are used, so
# $s0-$s7, $fp, $gp, $sp and the return path stay untouched.
# ------------------------------------------------------------------
        li      $t0, 0                  # best = 0
        blez    $a1, p_ret              # length <= 0 -> empty -> 0
        nop
        li      $t0, 1                  # best = 1 (one element is a run)
        li      $t1, 1                  # cur  = 1 (current run length)
        li      $t2, 1                  # i    = 1
        move    $t3, $a0                # $t3 -> arr[i-1]
        bge     $t2, $a1, p_ret         # length == 1 -> nothing to compare
        nop
p_loop:
        lw      $t4, 0($t3)             # prev = arr[i-1]
        lw      $t5, 4($t3)             # cur  = arr[i]
        slt     $t6, $t4, $t5           # signed compare: prev < cur ?
        beq     $t6, $zero, p_reset     # not increasing -> restart run
        nop
        addi    $t1, $t1, 1             # cur = cur + 1
        j       p_best
        nop
p_reset:
        li      $t1, 1                  # cur = 1
p_best:
        slt     $t7, $t0, $t1           # best < cur ?
        beq     $t7, $zero, p_next      # keep old best
        nop
        move    $t0, $t1                # best = cur
p_next:
        addi    $t3, $t3, 4             # advance pointer to next pair
        addi    $t2, $t2, 1             # i = i + 1
        blt     $t2, $a1, p_loop        # while i < length
        nop
p_ret:
        move    $v0, $t0                # low 32 bits of the result
        jr      $ra                     # return to caller
        nop