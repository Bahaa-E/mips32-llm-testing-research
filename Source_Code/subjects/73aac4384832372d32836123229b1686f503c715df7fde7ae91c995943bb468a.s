# ---------------------------------------------------------------
# probe: unsigned absolute difference of two signed 32-bit words
#   in :  $a0 = x (signed), $a1 = y (signed)
#   out:  $v0 = |x - y| (low 32 bits, unsigned interpretation)
#   clobbers: $v0 only (caller-saved); $s0-$s7, $fp, $gp, $sp
#             and $ra are untouched, so the 8-byte-aligned stack
#             and the caller return path are preserved.
# ---------------------------------------------------------------
probe:
    subu    $v0, $a0, $a1       # d = x - y, low 32 bits (wraparound)
    bltz    $v0, p_negate       # signed d < 0 ? need magnitude
    nop
p_done:
    jr      $ra                 # return to caller
    nop
p_negate:
    subu    $v0, $zero, $v0     # d = 0 - d (two's complement magnitude)
    b       p_done              # single exit path
    nop