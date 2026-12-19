probe:
# ------------------------------------------------------------------
# probe($a0 = const int *a, $a1 = int n)  ->  $v0
#
#   $v0 = max { a[i] - a[j] : 0 <= i < j < n }   (low 32 bits)
#          0 if n < 2 (no pair) or if every difference is negative.
#
#   Method: for each j the best partner i is the one holding the
#   largest value seen so far, so keep a running prefix maximum
#   pmax = max(a[0..j-1]) and test  pmax - a[j]  against the best.
#
#   Clobbers only $t0-$t6 and $v0.  $ra, $sp, $s0-$s7, $fp, $gp are
#   never written, so the 8-byte-aligned stack and the return path
#   are restored automatically.  No stack frame is needed.
# ------------------------------------------------------------------

        slti    $t0, $a1, 2           # $t0 = (n < 2) ? 1 : 0
        bne     $t0, $zero, p_zero    # no pair exists -> 0
        nop

        lw      $t1, 0($a0)           # $t1 = pmax = a[0]
        lw      $t2, 4($a0)           # $t2 = a[1]
        sub     $t3, $t1, $t2         # $t3 = best = a[0] - a[1]
        slt     $t6, $t1, $t2         # $t6 = (a[0] < a[1])
        beq     $t6, $zero, p_seed    # prefix max already a[0]
        nop
        move    $t1, $t2              # pmax = a[1]
p_seed:
        addiu   $t4, $a0, 8           # $t4 = &a[2]  (j = 2)
        sll     $t5, $a1, 2           # 4*n
        add     $t5, $a0, $t5         # $t5 = &a[n]  (one past the end)
        b       p_loop
        nop

p_loop:                               # j = ($t4 - $a0)/4,  2 <= j < n
        lw      $t2, 0($t4)           # $t2 = a[j]
        sub     $t0, $t1, $t2         # $t0 = pmax - a[j]  (best diff ending at j)
        slt     $t6, $t3, $t0         # $t6 = (best < diff)
        beq     $t6, $zero, p_pmax    # keep the previous best
        nop
        move    $t3, $t0              # best = diff
p_pmax:
        slt     $t6, $t2, $t1         # $t6 = (a[j] < pmax)
        bne     $t6, $zero, p_next    # a[j] does not raise the prefix max
        nop
        move    $t1, $t2              # pmax = a[j]
p_next:
        addiu   $t4, $t4, 4           # advance to the next j
        blt     $t4, $t5, p_loop      # while &a[j+1] < &a[n]
        nop

        bltz    $t3, p_zero           # every difference was negative -> 0
        nop
        move    $v0, $t3              # return the low 32 bits of the maximum
        jr      $ra
        nop

p_zero:
        move    $v0, $zero            # return 0
        jr      $ra
        nop