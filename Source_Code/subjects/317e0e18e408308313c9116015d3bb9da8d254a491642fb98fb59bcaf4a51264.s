# probe: count strict rises a[i+1] > a[i] over a[0..n-1]
#   $a0 = base of read-only word array, $a1 = n (0..16)
#   returns low 32 bits of the count in $v0
#   uses only caller-saved temporaries: $v0, $t0-$t7
#   $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are untouched
        li      $v0, 0                  # result = 0
        li      $t0, 2                  # a pair needs two elements
        slt     $t1, $t0, $a1           # 2 < n ?
        beq     $t1, $zero, p_ret       # n = 0 or 1 -> no adjacent pairs
        nop
        move    $t2, $a0                # p -> a[i]
        lw      $t3, 0($t2)             # cur = a[i]
        addiu   $t4, $t2, 4             # p -> a[i+1]
        addiu   $t6, $a1, -1            # comparisons left = n-1
p_loop:
        lw      $t5, 0($t4)             # nxt = a[i+1]
        slt     $t7, $t3, $t5           # signed strict rise?
        addu    $v0, $v0, $t7           # accumulate (low 32 bits)
        addiu   $t6, $t6, -1            # one pair consumed
        beq     $t6, $zero, p_ret       # last pair examined
        nop
        move    $t3, $t5                # cur = nxt
        addiu   $t4, $t4, 4             # advance to next element
        b       p_loop
        nop
p_ret:
        jr      $ra                     # return to caller
        nop