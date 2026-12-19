probe:
# ---------------------------------------------------------------------
# probe(x) -> smallest k >= 0 with 2^k >= x        (1 <= x <= 0x7FFFFFFF)
#
#   in :  $a0 = x          (32-bit word)
#   out:  $v0 = k          (low 32 result bits, 0 <= k <= 31)
#
#   k == bit_length(x - 1)   (bit_length(0) == 0)
#
#   clobbers only caller-saved $t0-$t2 and $v0.
#   $s0-$s7, $fp, $gp, $ra and $sp (8-byte aligned) are left untouched.
# ---------------------------------------------------------------------
    addiu   $t0, $a0, -1               # $t0 = m = x - 1   (0 <= m <= 0x7FFFFFFE)
    beq     $t0, $zero, p_zero         # x == 1  ->  2^0 >= 1  ->  k = 0
    nop
    li      $v0, 0                     # k = 0
    li      $t1, 16                    # bit probe: 16, 8, 4, 2, 1
p_probe:
    srlv    $t2, $t0, $t1              # $t2 = m >> probe
    beq     $t2, $zero, p_next         # m < 2^probe : this bit is not needed
    nop
    addu    $v0, $v0, $t1              # k += probe
    srlv    $t0, $t0, $t1              # m >>= probe
p_next:
    srli    $t1, $t1, 1                # probe >>= 1
    bne     $t1, $zero, p_probe        # keep probing while probe != 0
    nop
    addiu   $v0, $v0, 1                # k = (index of highest set bit) + 1
    jr      $ra                        # return to caller
    nop
p_zero:
    li      $v0, 0                     # x == 1 : 2^0 = 1 >= 1
    jr      $ra                        # return to caller
    nop