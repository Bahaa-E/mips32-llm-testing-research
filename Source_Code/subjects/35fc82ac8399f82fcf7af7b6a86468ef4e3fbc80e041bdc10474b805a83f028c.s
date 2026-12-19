probe:
# ------------------------------------------------------------------
# probe:  $v0 = number of decimal digits of abs($a0)
#         (zero counts as one digit; 0x80000000 -> 10 digits)
# Uses only caller-saved temporaries, so $s0-$s7, $fp, $gp, $ra
# and the 8-byte-aligned $sp are left untouched.
# ------------------------------------------------------------------

# ---- magnitude = |x| treated as an unsigned 32-bit word ----
    sra   $t0, $a0, 31          # $t0 = sign mask (0x00000000 or 0xFFFFFFFF)
    xor   $t1, $a0, $t0         # conditional bitwise complement
    subu  $t1, $t1, $t0         # conditional negate  ->  |x| (unsigned)

# ---- count decimal digits of the unsigned magnitude ----
    li    $v0, 1                # every value has at least one digit
    li    $t2, 10               # unsigned divisor
p_probe_loop:
    sltu  $t3, $t1, $t2         # $t3 = (magnitude < 10) ?
    bne   $t3, $zero, p_probe_done
    nop                         # delay-slot filler
    addiu $v0, $v0, 1           # consume one more decimal digit
    divu  $t1, $t2              # unsigned divide: $t1 / 10 -> lo
    nop                         # HI/LA write latency filler
    nop                         # delay-slot filler
    mflo  $t1                   # quotient back into $t1
    j     p_probe_loop
    nop                         # delay-slot filler
p_probe_done:
    jr    $ra                   # return with digit count in $v0
    nop                         # delay-slot filler