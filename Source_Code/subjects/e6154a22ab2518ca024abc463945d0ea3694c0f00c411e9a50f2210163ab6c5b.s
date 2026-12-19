probe:
        li      $v0, 1                  # assume nondecreasing
        blez    $a1, p_probe_ret        # length 0 -> trivially nondecreasing
        nop
        move    $t0, $a0                # $t0 = cursor into the word array
        lw      $t1, 0($t0)             # $t1 = previous element (a[0])
p_probe_loop:
        addi    $t0, $t0, 4             # advance to next word
        lw      $t2, 0($t0)             # $t2 = current element
        slt     $t3, $t2, $t1           # $t3 = 1 if current < previous (signed)
        bnez    $t3, p_probe_fail       # order violated
        nop
        move    $t1, $t2                # previous = current
        addi    $a1, $a1, -1            # one fewer pair left to check
        bnez    $a1, p_probe_loop
        nop
p_probe_ret:
        jr      $ra                     # $v0 holds 1
        nop
p_probe_fail:
        li      $v0, 0                  # $v0 holds 0
        jr      $ra
        nop