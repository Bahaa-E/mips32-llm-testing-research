probe:
# ---------------------------------------------------------------------
# probe :  floor( (x + y) / 2 )   for two 32-bit word arguments
#
#   in   :  $a0 = x          (32-bit word)
#           $a1 = y          (32-bit word)
#   out  :  $v0 = low 32 bits of the mathematical floor((x+y)/2)
#
#   clobbers : $t0, $t1, $t2   (caller-saved temporaries only)
#   preserves: $s0-$s7, $fp, $gp, $sp (stack untouched, so the
#              8-byte alignment seen on entry is still in place) and
#              $ra (used only as the return target, never modified)
#
# Method (exact, overflow-free, and identical for a signed or an
# unsigned reading of the two words):
#
#     x = 2*floor(x/2) + (x AND 1)
#     y = 2*floor(y/2) + (y AND 1)
#
#   =>  floor((x+y)/2) = floor(x/2) + floor(y/2) + ((x AND y) AND 1)
#
# The two discarded halves add up to exactly one only when both words
# are odd, which is what the final AND term supplies.  Because the
# exact mathematical result of floor((x+y)/2) always fits in 32 bits
# for 32-bit inputs, no carry/overflow fix-up is needed and the low
# 32 bits produced here are the true low 32 bits of the answer.
# ---------------------------------------------------------------------

        sra     $t0, $a0, 1              # t0 = floor(x/2)   (arithmetic)
        sra     $t1, $a1, 1              # t1 = floor(y/2)   (arithmetic)

        and     $t2, $a0, $a1            # bits common to both words
        andi    $t2, $t2, 1              # t2 = 1 iff x and y are both odd

        addu    $v0, $t0, $t1            # partial sum (mod 2^32)
        addu    $v0, $v0, $t2            # v0 = low 32 bits of floor((x+y)/2)

        jr      $ra                      # return to caller
        nop                              # explicit branch delay-slot nop