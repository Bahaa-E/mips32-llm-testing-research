probe:
# ------------------------------------------------------------------
# int probe(const int *a, int n)   --  n in [0,16]
# counts i in [0,n-2] with a[i+1] > a[i]  (strict signed rise)
# returns low 32 bits of the count in $v0
#
# Clobbers only caller-saved: $v0, $t0-$t5
# Preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment untouched)
# ------------------------------------------------------------------
        li      $v0, 0                        # result = 0
        slti    $t0, $a1, 2                   # fewer than 2 elements -> no adjacent pair
        bne     $t0, $zero, p_ret             # n == 0 or n == 1: nothing to count
        nop                                   # delay slot after branch

        move    $t1, $a0                      # $t1 = &a[i]
        lw      $t3, 0($t1)                   # $t3 = a[i]   (previous element)
        addiu   $t2, $a1, -1                  # $t2 = n-1 = number of adjacent pairs

p_loop:
        lw      $t4, 4($t1)                   # $t4 = a[i+1] (current element)
        slt     $t5, $t3, $t4                 # signed strict rise: a[i] < a[i+1]
        addu    $v0, $v0, $t5                 # accumulate (low 32 bits, wrap by design)
        addiu   $t1, $t1, 4                   # advance window by one word
        move    $t3, $t4                      # current becomes previous
        bne     $t2, $zero, p_loop            # more pairs remaining?
        nop                                   # delay slot after branch

p_ret:
        jr      $ra                           # return to caller
        nop                                   # delay slot after jump