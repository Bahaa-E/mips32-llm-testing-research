probe:
# ---------------------------------------------------------------------
# $a0 = base address of word array (read-only)
# $a1 = length (0..16)
# returns in $v0 : max{ a[i]-a[j] : 0 <= j < i < n }  (i.e. i<j),
#                  floored at 0  -> 0 when every difference is negative
#                  or when n < 2 (no pair exists).
# Clobbers only caller-saved $t0-$t8 and $v0.
# $s0-$s7, $fp, $gp, $sp and $ra are untouched, so the 8-byte-aligned
# stack and the caller return path are automatically preserved.
# ---------------------------------------------------------------------

        li      $v0, 0                      # result starts at 0 (the floor)
        li      $t0, 2                      # a pair needs at least 2 elements
        blt     $a1, $t0, p_done            # n < 2 -> no pair -> return 0
        nop

        li      $t0, 0                      # j = 0  (right operand index)
p_outer:
        li      $t1, 0                      # i = 0  (left operand index)
p_inner:
        sll     $t2, $t1, 2                 # 4*i
        add     $t3, $a0, $t2               # &a[i]
        lw      $t4, 0($t3)                 # a[i]
        sll     $t5, $t0, 2                 # 4*j
        add     $t6, $a0, $t5               # &a[j]
        lw      $t7, 0($t6)                 # a[j]
        sub     $t8, $t4, $t7               # diff = a[i] - a[j]   (i < j)
        ble     $t8, $v0, p_next            # not larger than current best
        nop
        move    $v0, $t8                    # new best difference
p_next:
        addi    $t1, $t1, 1                 # ++i
        blt     $t1, $t0, p_inner           # while i < j
        nop
        addi    $t0, $t0, 1                 # ++j
        blt     $t0, $a1, p_outer           # while j < n
        nop

p_done:
        jr      $ra                         # return (best >= 0, else 0)
        nop