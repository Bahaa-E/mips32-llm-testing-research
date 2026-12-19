probe:
# ---------------------------------------------------------------------------
# probe: count the indices i (0 <= i < n) for which A[i] == B[i]
#   in : $a0 = base address of read-only word array A
#        $a1 = base address of read-only word array B
#        $a2 = common element count n (0 .. 16)
#   out: $v0 = low 32 bits of the match count
#   side effects: none.  Only caller-saved temporaries ($t0-$t6) and $v0 are
#                 used, so $s0-$s7, $fp and $gp are never disturbed.
#                 $sp is never modified, so the 8-byte-aligned stack is
#                 restored automatically; control returns through $ra.
# ---------------------------------------------------------------------------
        li      $v0, 0                      # running match count = 0
        blez    $a2, p_probe_ret            # n == 0 -> nothing to compare
        nop                                 # explicit nop in branch delay slot

        sll     $t3, $a2, 2                 # $t3 = n * 4  (byte size of arrays)
        addu    $t1, $a0, $t3               # $t1 = one-past-last address of A

p_probe_loop:
        lw      $t4, 0($a0)                 # A[i]  (signed word, read only)
        lw      $t5, 0($a1)                 # B[i]  (signed word, read only)
        xor     $t6, $t4, $t5               # 0 exactly when the words are equal
        sltiu   $t6, $t6, 1                 # $t6 = 1 if equal, 0 otherwise
        addu    $v0, $v0, $t6               # count += (A[i] == B[i])
        addiu   $a0, $a0, 4                 # advance A pointer to next word
        addiu   $a1, $a1, 4                 # advance B pointer to next word
        bne     $a0, $t1, p_probe_loop      # continue while A pointer < end
        nop                                 # explicit nop in branch delay slot

p_probe_ret:
        jr      $ra                         # return to caller
        nop                                 # explicit nop in jump delay slot