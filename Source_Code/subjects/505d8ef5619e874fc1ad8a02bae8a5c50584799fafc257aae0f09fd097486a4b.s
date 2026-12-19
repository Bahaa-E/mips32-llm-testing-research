probe:
                                # $a0 = x (signed), $a1 = y (signed)
                                # returns $v0 = |x - y|, low 32 bits (unsigned)
                                # clobbers: $v0 only (caller-saved)
                                # preserves: $s0-$s7, $fp, $gp, $ra, $sp
                                # stack: untouched, so 8-byte alignment is kept

    sub   $v0, $a0, $a1         # d = x - y  (32-bit two's-complement wrap)
    bltz  $v0, p_probe_abs      # signed d < 0 ?  -> need magnitude
    nop                         # explicit nop after control transfer (branch)

    jr    $ra                   # d >= 0 : |x - y| already in $v0
    nop                         # explicit nop after control transfer (jump)

p_probe_abs:
    sub   $v0, $zero, $v0       # $v0 = 0 - d = -d  (0x80000000 maps to itself)
    jr    $ra                   # return to caller, $v0 = |x - y|
    nop                         # explicit nop after control transfer (jump)