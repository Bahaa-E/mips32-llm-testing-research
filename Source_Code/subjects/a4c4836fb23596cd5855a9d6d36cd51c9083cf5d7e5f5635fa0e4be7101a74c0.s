probe:
# ------------------------------------------------------------------
# $a0 = base address of word array (read only)
# $a1 = length, 0..16
# returns $v0 = max over all i<j of (a[i]-a[j]), or 0 if every
#               difference is negative, or if there is no pair.
#
# Only caller-saved temporaries ($t0-$t5) are used, so $s0-$s7,
# $fp and $gp are untouched.  $sp is never modified, therefore the
# caller's 8-byte-aligned stack is preserved automatically.
# ------------------------------------------------------------------

    li    $v0, 0                 # best = 0 (no positive difference yet)
    slti  $t5, $a1, 2            # length < 2 ?
    bne   $t5, $zero, p_ret      # 0 or 1 element -> no pair, return 0
    nop

    lw    $t1, 0($a0)            # min = a[0]
    li    $t2, 1                 # j = 1
    addi  $t0, $a0, 4            # p -> &a[1]

p_loop:
    bge   $t2, $a1, p_done       # j >= n -> scan finished
    nop

    lw    $t3, 0($t0)            # cur = a[j]
    sub   $t4, $t3, $t1          # d = a[j] - min(a[0..j-1])
    blez  $t4, p_min             # d <= 0 : cannot improve best
    nop
    move  $v0, $t4               # best = d

p_min:
    bgt   $t1, $t3, p_next       # min already <= cur
    nop
    move  $t1, $t3               # min = cur

p_next:
    addi  $t0, $t0, 4            # advance pointer
    addi  $t2, $t2, 1            # j++
    j     p_loop
    nop

p_done:
p_ret:
    jr    $ra                    # return to caller (no frame was made)
    nop