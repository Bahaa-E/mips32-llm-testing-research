probe:
# probe: $v0 = max over i<j of (a[i] - a[j]), or 0 if none is positive.
# $a0 = word-array base (read-only), $a1 = length (0..16).
# Uses only caller-saved temporaries, so $s0-$s7, $fp, $gp, $ra and $sp
# are left untouched (stack stays 8-byte aligned).

    li    $v0, 0                 # best = 0 (no pair / all differences negative)
    blez  $a1, p_ret             # length 0 (or degenerate) -> nothing to compare
    nop

    lw    $t1, 0($a0)            # $t1 = running minimum a[0..i-1]
    li    $t2, 1                 # $t2 = i, start at index 1

p_loop:
    bge   $t2, $a1, p_done       # i >= n -> finished
    nop

    sll   $t3, $t2, 2            # byte offset = 4*i
    add   $t4, $a0, $t3
    lw    $t5, 0($t4)            # $t5 = a[i]

    sub   $t6, $t5, $t1          # candidate = a[i] - min(a[0..i-1])
    ble   $t6, $v0, p_skip       # keep only strictly larger candidates
    nop
    move  $v0, $t6

p_skip:
    bge   $t1, $t5, p_next       # if min <= a[i], minimum unchanged
    nop
    move  $t1, $t5               # new running minimum

p_next:
    addi  $t2, $t2, 1
    j     p_loop
    nop

p_done:
p_ret:
    jr    $ra                    # return low 32 bits of result in $v0
    nop