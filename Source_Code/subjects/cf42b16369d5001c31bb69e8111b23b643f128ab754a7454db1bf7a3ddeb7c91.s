probe:                          # $a0 = base of word array (read-only), $a1 = length (0..16)
                                # returns $v0 = length of longest strictly increasing run
                                # touches only $t0-$t7 and $v0: $s0-$s7, $fp, $gp, $ra, $sp untouched
        blez    $a1, p_empty                 # n <= 0  ->  empty array, answer is 0
        nop

        li      $v0, 1                       # best = 1 (a single element is a run of 1)
        li      $t0, 1                       # cur  = 1
        addiu   $t1, $a0, 4                  # $t1 -> &arr[1]
        addiu   $t4, $a1, -1                 # $t4 = number of comparisons left = n-1
        blez    $t4, p_done                  # n == 1 -> nothing to compare
        nop

p_loop:
        lw      $t5, 0($t1)                  # arr[i]
        lw      $t6, -4($t1)                 # arr[i-1]
        slt     $t7, $t6, $t5                # $t7 = (arr[i-1] < arr[i])  signed compare
        beq     $t7, $zero, p_restart        # not strictly increasing -> run broken
        nop

        addiu   $t0, $t0, 1                  # ++cur
        slt     $t7, $v0, $t0                # cur > best ?
        beq     $t7, $zero, p_advance        # no -> keep old best
        nop
        move    $v0, $t0                     # best = cur

p_advance:
        addiu   $t1, $t1, 4                  # slide window to the next pair
        addiu   $t4, $t4, -1                 # one comparison consumed
        bne     $t4, $zero, p_loop           # more pairs to inspect
        nop

p_done:
        jr      $ra                          # return best in $v0 (stack pointer never moved)
        nop

p_restart:
        li      $t0, 1                       # cur = 1, start a fresh run at arr[i]
        j       p_advance
        nop

p_empty:
        li      $v0, 0                       # length 0 -> result 0
        jr      $ra
        nop