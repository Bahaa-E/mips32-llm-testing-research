probe:
# -------------------------------------------------------------------------
# probe(x) -> smallest k >= 0 such that 2^k >= x        (1 <= x <= 2^31-1)
#
#   in :  $a0 = x                       (32-bit word)
#   out:  $v0 = k                       (low 32 result bits)
#
#   clobbers : $t0-$t4, $v0   (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp (untouched, stays 8-byte aligned),
#              $ra (used read-only, normal return path)
#
#   Method:
#     1) scan h = 31 .. 0 for the first h with 2^h <= x   (unsigned compare)
#        => 2^h <= x < 2^(h+1), i.e. h = floor(log2(x))
#     2) if x is an exact power of two (x & (x-1) == 0) then k = h
#        otherwise                                     k = h + 1
# -------------------------------------------------------------------------

        addiu   $v0, $zero, 0          # defensive default (x >= 1 always hits below)
        addiu   $t0, $zero, 31         # candidate exponent, counts 31 -> 0

p_scan:
        addiu   $t1, $zero, 1          # t1 = 1
        sllv    $t1, $t1, $t0          # t1 = 1 << t0  = 2^t0
        sltu    $t2, $a0, $t1          # t2 = 1 iff x < 2^t0 (unsigned, safe for 2^31)
        bne     $t2, $zero, p_next     # 2^t0 too big -> try a smaller power
        nop
        add     $v0, $zero, $t0        # h = t0 : 2^h <= x < 2^(h+1)
        j       p_pow2
        nop

p_next:
        addiu   $t0, $t0, -1           # decrement candidate
        bgez    $t0, p_scan            # t0 >= 0 -> keep scanning
        nop

p_pow2:
        addiu   $t3, $a0, -1           # t3 = x - 1
        and     $t4, $a0, $t3          # t4 = x & (x-1)
        bne     $t4, $zero, p_round    # non-zero => x is not a power of two
        nop
        jr      $ra                    # x == 2^h exactly -> k = h
        nop

p_round:
        addiu   $v0, $v0, 1            # k = h + 1  (round the log up)
        jr      $ra
        nop