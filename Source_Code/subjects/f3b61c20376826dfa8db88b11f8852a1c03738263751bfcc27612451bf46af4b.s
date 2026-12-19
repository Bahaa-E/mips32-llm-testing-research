probe:
# ------------------------------------------------------------------
# Signed median of three 32-bit words.
#   in : $a0, $a1, $a2        out : $v0 (low 32 result bits)
#   median = max( min(a,b), min( max(a,b), c ) )
#
# Only caller-saved temporaries ($t0-$t4) are used, so $s0-$s7, $fp,
# $gp are preserved, $sp is never modified (8-byte alignment intact),
# and the caller return path via $ra is untouched.
# ------------------------------------------------------------------

    move    $t0, $a0                 # t0 = a
    move    $t1, $a1                 # t1 = b
    ble     $t1, $t0, p_min_end      # signed: b <= a  -> keep a
    nop
    move    $t0, $t1                 # signed: b >  a  -> t0 = b
p_min_end:
    nop                              # t0 = min(a,b)

    move    $t2, $a0                 # t2 = a
    move    $t3, $a1                 # t3 = b
    bge     $t3, $t2, p_max_end      # signed: b >= a  -> keep a
    nop
    move    $t2, $t3                 # signed: b <  a  -> t2 = b
p_max_end:
    nop                              # t2 = max(a,b)

    move    $t4, $a2                 # t4 = c
    ble     $t4, $t2, p_cmin_end     # signed: c <= max(a,b) -> keep it
    nop
    move    $t2, $t4                 # signed: c >  max(a,b) -> t2 = c
p_cmin_end:
    nop                              # t2 = min(max(a,b), c)

    move    $v0, $t2                 # v0 = min(max(a,b), c)
    ble     $t0, $t2, p_out_end      # signed: min(a,b) <= t2 -> keep t2
    nop
    move    $v0, $t0                 # signed: min(a,b) >  t2 -> v0 = min(a,b)
p_out_end:
    nop                              # v0 = median (low 32 bits)

    jr      $ra                      # return to caller
    nop