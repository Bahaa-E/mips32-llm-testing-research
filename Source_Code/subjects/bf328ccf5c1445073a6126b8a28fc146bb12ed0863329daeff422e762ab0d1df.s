probe:
# ------------------------------------------------------------------
# probe -- count the number of distinct values in a word array
#
#   in :  $a0 = base address of the (read-only) word array
#         $a1 = length n, 0 <= n <= 16
#   out:  $v0 = number of distinct elements (low 32 result bits)
#
#   clobbers only caller-saved: $a0-$a3, $t0-$t9, $v0, $v1
#   leaves untouched: $s0-$s7, $fp, $gp, $ra, $sp (stack stays
#   8-byte aligned because no push/pop is ever performed)
#
#   method: O(n^2) scan, n <= 16 so at most 256 comparisons;
#   element i is counted only when no earlier element equals it.
# ------------------------------------------------------------------

        li      $v0, 0                  # distinct = 0
        move    $t0, $a0                # $t0 = array base
        move    $t1, $a1                # $t1 = n
        li      $t2, 0                  # $t2 = i (element index)
        li      $t3, 0                  # $t3 = i*4 (byte offset)
        blez    $t1, p_ret              # n == 0 -> answer stays 0
        nop

p_outer:
        add     $t4, $t0, $t3           # $t4 = &a[i]
        lw      $t5, 0($t4)             # $t5 = x = a[i]
        move    $t6, $t0                # $t6 = &a[0] (scan pointer)
        li      $v1, 0                  # $v1 = 0 -> x not seen yet

p_inner:
        beq     $t6, $t4, p_idone       # reached &a[i]: stop scanning
        nop
        lw      $t7, 0($t6)             # $t7 = a[j]
        beq     $t7, $t5, p_dup         # a[j] == x -> duplicate
        nop
        addi    $t6, $t6, 4             # advance j
        j       p_inner                 # keep scanning
        nop

p_dup:
        li      $v1, 1                  # mark x as already counted

p_idone:
        bne     $v1, $zero, p_next      # duplicate -> do not count
        nop
        addi    $v0, $v0, 1             # first occurrence: distinct++

p_next:
        addi    $t3, $t3, 4             # offset += 4
        addi    $t2, $t2, 1             # i++
        blt     $t2, $t1, p_outer       # i < n -> next element
        nop

p_ret:
        jr      $ra                     # return to caller
        nop