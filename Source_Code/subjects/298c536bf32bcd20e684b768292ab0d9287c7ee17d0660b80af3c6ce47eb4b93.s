probe:
# ------------------------------------------------------------------
# $a0 = base address of word array (read-only)
# $a1 = length (0..16)
# returns in $v0 : max over i<j of (a[i]-a[j]), clamped below at 0
#
# Strategy: single pass.  Keep the smallest value seen so far (min)
# and the best (largest) difference found so far (best, starts at 0
# so that "all differences negative" or "no pair" yields 0).
#
# Clobbers only caller-saved $t0-$t5 and the return value $v0.
# $s0-$s7, $fp, $gp, $ra and $sp are untouched, so the 8-byte
# aligned stack and the caller return path are preserved.
# ------------------------------------------------------------------

    li      $v0, 0                 # default answer: 0
    slti    $t0, $a1, 2            # length < 2 ?  (0 or 1 -> no pair)
    bne     $t0, $zero, p_ret      # yes -> return 0
    nop

    lw      $t1, 0($a0)            # $t1 = min = a[0]
    addi    $t2, $a0, 4            # $t2 = &a[1]
    addi    $t3, $a1, -1           # $t3 = number of remaining elements

p_loop:
    lw      $t4, 0($t2)            # $t4 = a[j]
    sub     $t5, $t4, $t1          # $t5 = a[j] - min_so_far
    ble     $t5, $v0, p_check      # difference not better -> keep best
    nop
    move    $v0, $t5               # new best difference

p_check:
    bge     $t4, $t1, p_next       # a[j] >= min -> min unchanged
    nop
    move    $t1, $t4               # new minimum

p_next:
    addi    $t2, $t2, 4            # advance pointer
    addi    $t3, $t3, -1           # one fewer element
    bnez    $t3, p_loop            # more elements?
    nop

p_ret:
    jr      $ra                    # return low 32 bits of result in $v0
    nop