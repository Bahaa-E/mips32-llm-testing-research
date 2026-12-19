# ------------------------------------------------------------------
# probe: count the indices at which two equal-length word arrays hold
#        identical words.
#
#   in :  $a0 = base of array A (read-only, word aligned)
#         $a1 = base of array B (read-only, word aligned)
#         $a2 = common length n, 0 <= n <= 16
#   out:  $v0 = low 32 bits of the number of matching indices
#
#   clobbers only caller-saved temporaries ($t0-$t6);
#   $s0-$s7, $fp, $gp, $ra, $sp are never modified, so the
#   8-byte-aligned stack and the caller return path are intact.
#   No stack frame is needed (no nested calls are made).
# ------------------------------------------------------------------
probe:
        li      $t0, 0                    # i = 0
        move    $v0, $zero                # count = 0
        b       p_probe_test              # enter through the loop test
        nop

p_probe_body:
        sll     $t1, $t0, 2               # byte offset = i * 4
        add     $t2, $a0, $t1
        lw      $t3, 0($t2)               # A[i]
        add     $t4, $a1, $t1
        lw      $t5, 0($t4)               # B[i]
        bne     $t3, $t5, p_probe_next    # words differ -> skip the count
        nop
        addiu   $v0, $v0, 1               # words equal -> count++
        b       p_probe_next
        nop

p_probe_next:
        addiu   $t0, $t0, 1               # i++

p_probe_test:
        sltu    $t6, $t0, $a2             # i < n  (unsigned, n <= 16)
        bne     $t6, $zero, p_probe_body
        nop

        move    $v0, $v0                  # result already in $v0
        jr      $ra                       # return to caller
        nop