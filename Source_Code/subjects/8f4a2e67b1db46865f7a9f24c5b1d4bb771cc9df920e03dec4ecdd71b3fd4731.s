probe:
# ------------------------------------------------------------------
# probe -- count the indices i, 0 <= i < $a2, for which
#              word i of the array at $a0  ==  word i of the array at $a1
#
#   in :  $a0 = base address of word array A (read only, word aligned)
#         $a1 = base address of word array B (read only, word aligned)
#         $a2 = common element count, 0 <= $a2 <= 16
#   out:  $v0 = low 32 bits of the number of matching indices
#
#   register use: only caller-saved temporaries ($t0-$t4) and $v0.
#   $s0-$s7, $fp, $gp are never written; $sp is never modified, so the
#   caller's 8-byte-aligned stack stays exactly as it was found, and
#   $ra is only jumped through, never changed, so the caller return
#   path is preserved.  No stack frame is needed for a leaf routine.
# ------------------------------------------------------------------
        move    $v0, $zero             # $v0 = running match count = 0
        blez    $a2, p_probe_ret       # empty (or invalid) length -> 0 matches
        nop                            # explicit filler after control transfer
        move    $t0, $a0               # $t0 = &A[i]
        move    $t1, $a1               # $t1 = &B[i]
        move    $t2, $zero             # $t2 = i

p_probe_loop:
        lw      $t3, 0($t0)            # $t3 = A[i]
        lw      $t4, 0($t1)            # $t4 = B[i]
        bne     $t3, $t4, p_probe_next # words differ -> do not count
        nop                            # explicit filler after control transfer
        addiu   $v0, $v0, 1            # words equal -> bump the count

p_probe_next:
        addiu   $t0, $t0, 4            # next A element
        addiu   $t1, $t1, 4            # next B element
        addiu   $t2, $t2, 1            # next index
        bne     $t2, $a2, p_probe_loop # more elements left?
        nop                            # explicit filler after control transfer

p_probe_ret:
        jr      $ra                    # back to the caller, $v0 holds result
        nop                            # explicit filler after control transfer