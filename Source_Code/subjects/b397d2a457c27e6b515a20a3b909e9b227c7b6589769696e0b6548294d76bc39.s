probe:
# ---------------------------------------------------------------------
# probe : clamp a signed 32-bit word into an inclusive range
#
#   in :  $a0 = x ,  $a1 = lo ,  $a2 = hi        (lo <= hi, signed order)
#   out:  $v0 = low 32 bits of clamp(x, lo, hi)
#
#   Only caller-saved $t0-$t3 are touched, so $s0-$s7, $fp, $gp, $ra
#   and the 8-byte-aligned $sp are left exactly as found (no frame is
#   needed, hence nothing to restore).  p_clamp is entered by a tail
#   jump, so it returns straight to probe's caller through $ra.
# ---------------------------------------------------------------------
    move    $t0, $a0             # t0 = x
    move    $t1, $a1             # t1 = lo
    move    $t2, $a2             # t2 = hi
    j       p_clamp              # tail call into the clamp helper
    nop

p_clamp:
    slt     $t3, $t0, $t1        # t3 = (x < lo) ? 1 : 0   (signed)
    beq     $t3, $zero, p_upper  # not below the range -> test the top
    nop
    move    $v0, $t1             # x < lo  =>  result = lo
    jr      $ra                  # back to probe's caller
    nop

p_upper:
    slt     $t3, $t2, $t0        # t3 = (hi < x) ? 1 : 0   (signed)
    beq     $t3, $zero, p_mid    # not above the range -> x is inside
    nop
    move    $v0, $t2             # x > hi  =>  result = hi
    jr      $ra                  # back to probe's caller
    nop

p_mid:
    move    $v0, $t0             # lo <= x <= hi  =>  result = x
    jr      $ra                  # back to probe's caller
    nop