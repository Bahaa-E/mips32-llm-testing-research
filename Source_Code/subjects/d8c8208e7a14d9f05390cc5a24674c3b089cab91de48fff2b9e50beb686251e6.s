# ---------------------------------------------------------------------
# probe: signed 32-bit clamp of x into the inclusive range [lo, hi]
#   in : $a0 = x, $a1 = lo, $a2 = hi      (lo <= hi, signed order)
#   out: $v0 = low 32 result bits
#   clobbers: $t0, $t1 only (caller-saved scratch)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment untouched)
# ---------------------------------------------------------------------
probe:
        move    $t0, $a0                # $t0 = x
        slt     $t1, $t0, $a1           # $t1 = 1 when x < lo
        beq     $t1, $zero, p_probe_high
        nop                             # delay slot
        move    $v0, $a1                # x < lo  -> return lo
        j       p_probe_done
        nop                             # delay slot
p_probe_high:
        slt     $t1, $a2, $t0           # $t1 = 1 when hi < x
        beq     $t1, $zero, p_probe_mid
        nop                             # delay slot
        move    $v0, $a2                # x > hi  -> return hi
        j       p_probe_done
        nop                             # delay slot
p_probe_mid:
        move    $v0, $t0                # lo <= x <= hi -> return x
p_probe_done:
        jr      $ra                     # no stack frame was created,
        nop                             # so $sp and $ra are already intact