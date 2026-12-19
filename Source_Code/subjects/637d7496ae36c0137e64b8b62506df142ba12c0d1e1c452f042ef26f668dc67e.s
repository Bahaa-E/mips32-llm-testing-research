probe:
# ---------------------------------------------------------------------------
# probe(x, y) -> gcd(|x|, |y|), unsigned, low 32 bits in $v0
#   $a0 = x (32-bit word), $a1 = y (32-bit word)
#   gcd(0,0) = 0
#
# Leaf routine: only $t0-$t3 and $v0 are clobbered (caller-saved), so
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp are left untouched,
# and control is handed straight back through $ra.
# ---------------------------------------------------------------------------
    move    $t0, $a0            # u = x
    move    $t1, $a1            # v = y

    sra     $t2, $t0, 31        # sign mask of x: 0x00000000 or 0xFFFFFFFF
    xor     $t0, $t0, $t2
    subu    $t0, $t0, $t2       # u = |x|   (0x80000000 maps to 0x80000000)

    sra     $t3, $t1, 31        # sign mask of y: 0x00000000 or 0xFFFFFFFF
    xor     $t1, $t1, $t3
    subu    $t1, $t1, $t3       # v = |y|

p_loop:                         # Euclid on the unsigned magnitudes
    beq     $t1, $zero, p_done  # v == 0 -> u is the gcd (covers gcd(0,0)=0)
    nop
    divu    $t0, $t1            # unsigned u / v   (v is non-zero here)
    mfhi    $t2                 # r = u mod v
    move    $t0, $t1            # u <- v
    move    $t1, $t2            # v <- r
    b       p_loop
    nop

p_done:
    move    $v0, $t0            # result (already the low 32 bits)
    jr      $ra                 # return to caller
    nop