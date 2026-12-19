probe:
# ---------------------------------------------------------------------------
# probe :  $v0 = floor((x + y) / 2)   -- low 32 bits of the mathematical result
#          $a0 = x ,  $a1 = y         -- 32-bit two's-complement words
#
# The exact sum of two signed words needs 33 bits, so the addition is done as
# a 64-bit signed value  hi:lo = sext(x) + sext(y)  and the floor division by
# two is the 64-bit arithmetic right shift of that value.  Only the low half
# of the shifted value is returned:
#
#     lo = x + y                (wrap-around, carry captured separately)
#     hi = (x>>31) + (y>>31) + carry
#     result = (lo >>u 1) | (bit0 of hi << 31)
#
# Clobbers : $t0, $t1, $t2, $t3, $v0   (caller-saved only)
# Preserves : $s0-$s7, $fp, $gp, $ra and $sp (stack never touched, so it
#             stays 8-byte aligned; the return path through $ra is intact)
# ---------------------------------------------------------------------------
        sra     $t0, $a0, 31              # $t0 = x >> 31  (0 or -1)
        sra     $t1, $a1, 31              # $t1 = y >> 31  (0 or -1)
        addu    $t2, $a0, $a1             # $t2 = low 32 bits of x + y
        sltu    $t3, $t2, $a0             # $t3 = 1 iff unsigned carry out of the low word
        addu    $t3, $t3, $t0             # accumulate high-word contributions
        addu    $t3, $t3, $t1             # $t3 = high 32 bits of the signed sum
        srl     $v0, $t2, 1               # bits 1..31 of the sum land in bits 0..30
        sll     $t3, $t3, 31              # bit 32 of the sum (bit 0 of hi) -> bit 31
        or      $v0, $v0, $t3             # $v0 = floor((x+y)/2), low 32 bits
        jr      $ra                       # back to the caller
        nop                               # explicit delay-slot filler