probe:
# ------------------------------------------------------------------
# probe(x, lo, hi)  ->  clamp(x, lo, hi)      (signed, inclusive)
#
#   $a0 = x      value to be clamped   (32-bit word)
#   $a1 = lo     lower bound           (32-bit word, lo <= hi signed)
#   $a2 = hi     upper bound           (32-bit word)
#
#   returns the low 32 result bits in $v0
#
#   Clobbers only caller-saved $t0 (and the assembler temporaries of
#   the educational pseudo-instructions).  $s0-$s7, $fp, $gp, $ra and
#   $sp are never written, so the 8-byte-aligned stack and the caller
#   return path are preserved exactly as they were found.
#   No I/O, no syscalls, no static data, no coprocessor state.
# ------------------------------------------------------------------

    move    $v0, $a0            # default answer: x is already in range

    blt     $a0, $a1, p_below   # signed: x <  lo ?
    nop                         # explicit filler after control transfer

    bgt     $a0, $a2, p_above   # signed: x >  hi ?
    nop                         # explicit filler after control transfer

    j       p_ret               # lo <= x <= hi : keep x unchanged
    nop                         # explicit filler after control transfer

p_below:
    move    $v0, $a1            # clamp upward to lo
    j       p_ret               # done
    nop                         # explicit filler after control transfer

p_above:
    move    $v0, $a2            # clamp downward to hi (falls into p_ret)

p_ret:
    jr      $ra                 # return to caller, $ra untouched
    nop                         # explicit filler after control transfer