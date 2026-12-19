probe:
# ------------------------------------------------------------------
# probe(x, lo, hi) -> clamp(x, lo, hi)     signed, inclusive bounds
#   in :  $a0 = x ,  $a1 = lo ,  $a2 = hi        (lo <= hi, signed)
#   out:  $v0 = low 32 bits of the clamped value
#   leaf routine: $s0-$s7, $fp, $gp untouched, $sp kept 8-byte
#   aligned, $ra saved and restored (caller return path intact)
# ------------------------------------------------------------------

        addiu   $sp, $sp, -16          # frame: 16 bytes => stays 8-byte aligned
        sw      $ra, 12($sp)           # save caller return path
        sw      $s0,  8($sp)           # save the one callee-saved reg we use

        move    $s0, $a0               # r = x

        slt     $t0, $a0, $a1          # signed: x < lo ?
        beq     $t0, $zero, p_have_lo
        nop                            # branch delay slot
        move    $s0, $a1               # r = lo   (lower clamp)

p_have_lo:
        slt     $t1, $a2, $s0          # signed: hi < r ?
        beq     $t1, $zero, p_have_hi
        nop                            # branch delay slot
        move    $s0, $a2               # r = hi   (upper clamp)

p_have_hi:
        move    $v0, $s0               # return low 32 result bits

        lw      $s0,  8($sp)           # restore callee-saved
        lw      $ra, 12($sp)           # restore caller return path
        addiu   $sp, $sp, 16           # restore 8-byte aligned stack
        jr      $ra
        nop                            # branch delay slot