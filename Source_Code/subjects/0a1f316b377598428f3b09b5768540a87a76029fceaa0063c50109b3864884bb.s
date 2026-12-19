# ------------------------------------------------------------------
# probe - signed median of three 32-bit words
#   in  : $a0, $a1, $a2   (32-bit words, signed comparison)
#   out : $v0             (low 32 result bits = median)
#   uses: $t0-$t2 only (caller-saved scratch)
#   keeps: $s0-$s7, $fp, $gp, $ra, and $sp (never touched, so the
#          8-byte-aligned caller stack frame is left intact)
#   idea : median = a0 + a1 + a2 - min - max   (exact mod 2^32)
# ------------------------------------------------------------------
probe:
    move  $t0, $a0                 # t0 = running minimum
    slt   $t1, $a1, $t0            # a1 < min ?
    beq   $t1, $zero, p_min_b
    nop
    move  $t0, $a1                 # min = a1
p_min_b:
    slt   $t1, $a2, $t0            # a2 < min ?
    beq   $t1, $zero, p_max_a
    nop
    move  $t0, $a2                 # min = a2
p_max_a:
    move  $t2, $a0                 # t2 = running maximum
    slt   $t1, $t2, $a1            # max < a1 ?
    beq   $t1, $zero, p_max_b
    nop
    move  $t2, $a1                 # max = a1
p_max_b:
    slt   $t1, $t2, $a2            # max < a2 ?
    beq   $t1, $zero, p_mix
    nop
    move  $t2, $a2                 # max = a2
p_mix:
    add   $v0, $a0, $a1            # sum = a0 + a1
    add   $v0, $v0, $a2            # sum = a0 + a1 + a2  (mod 2^32)
    sub   $v0, $v0, $t0            # sum - min
    sub   $v0, $v0, $t2            # sum - min - max = median
    jr    $ra                      # back to caller
    nop