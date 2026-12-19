probe:
# ---------------------------------------------------------------
# probe  --  trailing zero-bit count (ctz)
#   in :  $a0 = 32-bit word
#   out:  $v0 = number of low-order zero bits; 32 when $a0 == 0
#   clobbers: $t0, $t1, $v0  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (leaf, no stack traffic)
# ---------------------------------------------------------------

        li      $v0, 32                 # default: word is all zeros
        beq     $a0, $zero, p_ret       # zero input -> result 32
        nop                             # explicit delay-slot filler

        li      $v0, 0                  # running count of trailing zeros
        move    $t0, $a0                # private working copy of the word

p_scan:
        andi    $t1, $t0, 1             # isolate the current lowest bit
        bne     $t1, $zero, p_out       # found the lowest set bit
        nop                             # explicit delay-slot filler

        srli    $t0, $t0, 1             # discard the zero bit, move up one
        addiu   $v0, $v0, 1             # tally one more trailing zero
        j       p_scan                  # keep scanning
        nop                             # explicit delay-slot filler

p_out:
        # $v0 already equals the index of the lowest set bit,
        # i.e. the exact trailing zero count (0 <= $v0 <= 31).

p_ret:
        jr      $ra                     # return to caller
        nop                             # explicit delay-slot filler