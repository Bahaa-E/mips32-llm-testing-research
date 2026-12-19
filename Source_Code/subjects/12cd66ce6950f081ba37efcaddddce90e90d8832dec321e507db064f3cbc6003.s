probe:                          # $a0 = word-array base (read-only), $a1 = length (0..16)
                                # returns $v0 = 1 if signed nondecreasing, else 0
                                # uses only caller-saved $t registers:
                                #   $sp, $s0-$s7, $fp, $gp are never touched
        li      $v0, 1                  # default answer: nondecreasing
        blez    $a1, p_done             # length 0 (or less) -> vacuously sorted
        nop
        move    $t0, $a0                # $t0 = cursor over the array
        lw      $t1, 0($t0)             # $t1 = previous element (signed word)
        addi    $t2, $a1, -1            # $t2 = number of comparisons = n-1

p_loop:                               # invariant: $t1 = element at $t0-4
        addi    $t0, $t0, 4             # advance cursor by one word
        lw      $t3, 0($t0)             # $t3 = current element (signed word)
        slt     $t4, $t3, $t1           # signed compare: $t4 = 1 if current < previous
        bne     $t4, $zero, p_fail      # strict decrease found -> answer 0
        nop
        move    $t1, $t3                # slide the comparison window forward
        addi    $t2, $t2, -1            # one fewer comparison left
        bne     $t2, $zero, p_loop      # repeat while comparisons remain
        nop
        j       p_done                  # all pairs checked, keep result 1
        nop

p_fail:
        li      $v0, 0                  # not nondecreasing

p_done:
        jr      $ra                     # 8-byte-aligned $sp and $ra path preserved
        nop