probe:
# ------------------------------------------------------------------
# probe : smallest k with 2^k >= x
#   in  : $a0 = x        (1 <= x <= 0x7FFFFFFF)
#   out : $v0 = k        (0 <= k <= 31)
#   clobbers : $t0, $t1, $t2   (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, and $sp (never touched, so the
#              8-byte-aligned stack frame of the caller stays intact)
# ------------------------------------------------------------------
    addiu $t1, $zero, -1        # $t1 = -1  (bit-position counter seed)
    move  $t0, $a0              # $t0 = working copy of x

p_probe_scan:                   # find h = index of highest set bit
    addiu $t1, $t1, 1           # advance bit position
    srli  $t0, $t0, 1           # shift out the lowest remaining bit
    bne   $t0, $zero, p_probe_scan
    nop                         # explicit delay-slot filler

    # $t1 = h = floor(log2(x))  ->  2^h <= x < 2^(h+1)

    addiu $t2, $a0, -1          # $t2 = x - 1
    and   $t2, $a0, $t2         # $t2 = x & (x-1)  (zero iff power of two)
    bne   $t2, $zero, p_probe_round
    nop                         # explicit delay-slot filler

    move  $v0, $t1              # x == 2^h exactly  ->  k = h
    j     p_probe_ret
    nop                         # explicit delay-slot filler

p_probe_round:
    addiu $v0, $t1, 1           # 2^h < x  ->  k = h + 1

p_probe_ret:
    jr    $ra                   # back to caller, $sp unchanged
    nop                         # explicit delay-slot filler