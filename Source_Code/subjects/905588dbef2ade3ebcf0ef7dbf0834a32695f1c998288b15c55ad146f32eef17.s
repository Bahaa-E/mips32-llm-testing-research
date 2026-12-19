probe:
        # ------------------------------------------------------------------
        # probe -- signed median of three 32-bit words
        #
        #   in  : $a0, $a1, $a2   (32-bit words, interpreted as signed)
        #   out : $v0             (low 32 bits of the median)
        #
        #   clobbers : $t0-$t4 only (all caller-saved scratch)
        #   preserves: $s0-$s7, $fp, $gp  (never written)
        #             $sp                  (never written, so the 8-byte
        #                                   alignment of the incoming frame
        #                                   is handed back untouched)
        #             $ra                  (return path left intact)
        #
        #   method   : 3-compare sorting network  (0,1) (1,2) (0,1);
        #              after it, slot 1 holds the middle value.
        #              Signed compares via slt, so negative words sort
        #              below non-negative ones.
        # ------------------------------------------------------------------

        move    $t0, $a0                     # slot A = x
        move    $t1, $a1                     # slot B = y
        move    $t2, $a2                     # slot C = z

        # ---- compare-swap A,B : smallest sinks to $t0 -------------------
        slt     $t3, $t0, $t1                # $t3 = (A < B) signed
        beq     $t3, $zero, p_stage2         # already ordered -> no swap
        nop
        move    $t3, $t0
        move    $t0, $t1
        move    $t1, $t3

p_stage2:
        # ---- compare-swap B,C : largest sinks to $t2, median to $t1 -----
        slt     $t3, $t1, $t2                # $t3 = (B < C) signed
        beq     $t3, $zero, p_stage3         # already ordered -> no swap
        nop
        move    $t3, $t1
        move    $t1, $t2
        move    $t2, $t3

p_stage3:
        # ---- compare-swap A,B : final tidy-up (median already in $t1) ---
        slt     $t3, $t0, $t1                # $t3 = (A < B) signed
        beq     $t3, $zero, p_ret            # already ordered -> no swap
        nop
        move    $t3, $t0
        move    $t0, $t1
        move    $t1, $t3

p_ret:
        move    $v0, $t1                     # result = middle value
        jr      $ra                          # caller-saved regs free to die
        nop