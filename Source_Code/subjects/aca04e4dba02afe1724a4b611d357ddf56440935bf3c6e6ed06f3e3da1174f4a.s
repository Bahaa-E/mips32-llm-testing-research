probe:                          # $a0 = read-only word-array base, $a1 = length (0..16)
    li      $v0, 0              # $v0 = distinct-value counter (result)
    move    $t0, $a0            # $t0 -> current element being tested
    move    $t1, $a1            # $t1 = number of elements still to test
    beq     $t1, $zero, p_ret   # empty array -> 0 distinct values
    nop

p_outer:                        # test element at $t0
    lw      $t2, 0($t0)         # $t2 = candidate value
    move    $t3, $a0            # $t3 -> scan cursor over already-seen prefix
    move    $t4, $t0            # $t4 = exclusive end of already-seen prefix
    beq     $t3, $t4, p_new     # prefix empty -> candidate is certainly new
    nop

p_scan:                         # linear search of the prefix for a duplicate
    lw      $t5, 0($t3)         # $t5 = previously seen value
    beq     $t5, $t2, p_next    # duplicate found -> do not count again
    nop
    addiu   $t3, $t3, 4         # next word
    bne     $t3, $t4, p_scan    # keep scanning while cursor < end
    nop

p_new:                          # first occurrence of this value
    addiu   $v0, $v0, 1         # one more distinct value

p_next:                         # advance to the next array element
    addiu   $t0, $t0, 4         # next candidate
    addiu   $t1, $t1, -1        # one fewer element remaining
    bne     $t1, $zero, p_outer
    nop

p_ret:                          # $ra, $sp, $s0-$s7, $fp, $gp never modified
    jr      $ra                 # return to caller
    nop