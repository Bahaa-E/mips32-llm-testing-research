probe:
        # ---------------------------------------------------------------
        # probe(x, lo, hi) -> clamp(x, lo, hi)   (signed, inclusive)
        #   $a0 = x , $a1 = lo , $a2 = hi , lo <= hi (signed)
        #   result (low 32 bits) returned in $v0
        #   clobbers only caller-saved $t0 ; $s0-$s7, $fp, $gp untouched
        # ---------------------------------------------------------------
        addiu   $sp, $sp, -8              # 8-byte aligned frame
        sw      $ra, 4($sp)               # save caller return path

        slt     $t0, $a0, $a1             # t0 = 1  <=>  x < lo
        beq     $t0, $zero, p_hi          # inside/below? test upper bound
        nop                               # branch delay slot

        move    $v0, $a1                  # x < lo   -> return lo
        j       p_out
        nop                               # jump delay slot

p_hi:
        slt     $t0, $a2, $a0             # t0 = 1  <=>  hi < x
        beq     $t0, $zero, p_mid         # no -> x already in range
        nop                               # branch delay slot

        move    $v0, $a0                  # x > hi   -> return hi
        j       p_out
        nop                               # jump delay slot

p_mid:
        move    $v0, $a0                  # lo <= x <= hi -> return x

p_out:
        lw      $ra, 4($sp)               # restore caller return path
        addiu   $sp, $sp, 8               # restore 8-byte aligned stack
        jr      $ra
        nop                               # jump delay slot