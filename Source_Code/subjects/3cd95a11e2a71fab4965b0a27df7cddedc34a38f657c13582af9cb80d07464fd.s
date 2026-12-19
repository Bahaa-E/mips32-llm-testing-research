probe:
    # Unsigned absolute difference of the signed 32-bit words in $a0 (x) and $a1 (y).
    # Uses only caller-saved registers ($v0, $t0); $s0-$s7, $fp, $gp and $sp are untouched.
    subu    $v0, $a0, $a1       # d = x - y  (32-bit wraparound, low 32 bits)
    bltz    $v0, p_negate       # signed d < 0 ?
    nop                         # explicit delay-slot filler after branch
    jr      $ra                 # d >= 0 : result already final
    nop                         # explicit delay-slot filler after jump
p_negate:
    subu    $v0, $zero, $v0     # d = 0 - d  (two's-complement negate)
    jr      $ra                 # return low 32 bits of |x - y| in $v0
    nop                         # explicit delay-slot filler after jump