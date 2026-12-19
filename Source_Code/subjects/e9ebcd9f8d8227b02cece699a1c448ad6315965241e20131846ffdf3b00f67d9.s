probe:
# Unsigned absolute difference of the signed 32-bit words in $a0 (x) and $a1 (y).
# Result: low 32 bits of |x - y| returned in $v0.
# Clobbers only caller-saved $v0; $s0-$s7, $fp, $gp and $sp are left untouched.

    subu    $v0, $a0, $a1       # $v0 = (x - y) mod 2^32  (wrap-around subtract)
    bgez    $v0, p_probe_done   # signed x - y >= 0  ->  already the magnitude
    nop                         # branch delay slot
    subu    $v0, $zero, $v0     # signed x - y < 0   ->  $v0 = -(x - y) mod 2^32
p_probe_done:
    jr      $ra                 # return to caller (no stack frame was created)
    nop                         # jump delay slot