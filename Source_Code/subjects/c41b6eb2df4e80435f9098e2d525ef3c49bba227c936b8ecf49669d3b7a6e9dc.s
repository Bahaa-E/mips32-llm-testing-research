# ------------------------------------------------------------------
# probe : signed median of three 32-bit words
#   in  : $a0, $a1, $a2   (32-bit words, signed interpretation)
#   out : $v0             (low 32 result bits = the median word)
#   clobbers only caller-saved temporaries ($t0-$t3)
#   preserves $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned stack
#   (no stack traffic at all, so alignment is untouched)
#
#   Identity used:  median = a0 + a1 + a2 - min - max
#   The identity is exact over the integers, hence also exact
#   modulo 2^32, so wrap-around of the sum is harmless.
# ------------------------------------------------------------------
probe:
        move    $t0, $a0             # t0 = running min of {a0,a1}
        move    $t1, $a1             # t1 = running max of {a0,a1}

        slt     $t2, $t0, $t1        # t0 < t1 ?
        beq     $t2, $zero, p_pair_ok
        nop                          # delay slot / explicit nop
        move    $t0, $t1             # swap: min := a1
        move    $t1, $a0             # swap: max := a0
p_pair_ok:
        # here: $t0 <= $t1, {t0,t1} = {a0,a1} sorted

        slt     $t2, $t1, $a2        # a2 greater than current max ?
        beq     $t2, $zero, p_max_keep
        nop                          # delay slot / explicit nop
        move    $t1, $a2             # max := a2 (old max is the middle)
p_max_keep:

        slt     $t2, $t0, $a2        # a2 smaller than current min ?
        bne     $t2, $zero, p_min_keep
        nop                          # delay slot / explicit nop
        move    $t0, $a2             # min := a2
p_min_keep:
        # here: $t0 = min(a0,a1,a2), $t1 = max(a0,a1,a2)

        add     $v0, $a0, $a1        # partial sum
        add     $v0, $v0, $a2        # full sum (mod 2^32)
        sub     $v0, $v0, $t0        # drop the minimum
        sub     $v0, $v0, $t1        # drop the maximum -> median

        jr      $ra                  # return to caller
        nop                          # delay slot / explicit nop