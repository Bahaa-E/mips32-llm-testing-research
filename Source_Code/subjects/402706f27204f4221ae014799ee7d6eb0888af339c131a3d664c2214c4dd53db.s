# ------------------------------------------------------------------
# probe: unsigned absolute difference of signed x,y
#   in :  $a0 = x   (32-bit signed word)
#         $a1 = y   (32-bit signed word)
#   out:  $v0 = low 32 bits of |x - y|  (unsigned result)
#
#   Clobbers only caller-saved registers ($v0, $at, $t0-$t9).
#   $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp are untouched,
#   so the caller's stack frame and return path are preserved as-is.
#   No I/O, no syscalls, no static data, no coprocessor use.
# ------------------------------------------------------------------
probe:
        subu    $v0, $a0, $a1          # d = x - y  (mod 2^32, signed wrap)
        bltz    $v0, p_neg             # signed d < 0 ?  -> take magnitude
        nop                            # branch delay slot

p_pos:
        jr      $ra                    # return to caller
        nop                            # branch delay slot

p_neg:
        subu    $v0, $zero, $v0        # d = 0 - d  (0x80000000 maps to itself)
        j       p_pos                  # all cases done
        nop                            # branch delay slot