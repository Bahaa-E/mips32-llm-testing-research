probe:
# ------------------------------------------------------------------
# int probe(const int *a, int n)      $a0 = base, $a1 = n (0..16)
# returns 1 in $v0 if a[0] <= a[1] <= ... <= a[n-1] (signed), else 0
#
# Uses only caller-saved temporaries ($t0-$t5, $v0).
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are untouched,
# so the caller's frame and return path are restored automatically.
# ------------------------------------------------------------------

        li      $v0, 1              # optimistic answer: nondecreasing
        li      $t0, 2              # threshold for "something to check"
        blt     $a1, $t0, p_ret     # n = 0 or n = 1 -> trivially sorted
        nop                         # filled branch delay slot

        move    $t1, $a0            # $t1 -> &a[i]
        lw      $t2, 0($t1)         # $t2 = prev = a[0]
        li      $t3, 1              # $t3 = index of the element just read

p_loop:
        addi    $t1, $t1, 4         # advance to &a[i+1]
        lw      $t4, 0($t1)         # $t4 = cur = a[i+1]
        slt     $t5, $t4, $t2       # $t5 = 1 if cur < prev (signed)
        bne     $t5, $zero, p_fail  # order violated -> answer 0
        nop                         # filled branch delay slot

        addi    $t3, $t3, 1         # count the comparison just made
        blt     $t3, $a1, p_loop    # more pairs to test?
        nop                         # filled branch delay slot

p_ret:
        jr      $ra                 # return with $v0 = 1
        nop                         # filled jump delay slot

p_fail:
        move    $v0, $zero          # result = 0
        jr      $ra                 # return
        nop                         # filled jump delay slot