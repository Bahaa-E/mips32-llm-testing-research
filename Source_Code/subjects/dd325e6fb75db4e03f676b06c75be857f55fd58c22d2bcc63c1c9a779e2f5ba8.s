probe:
# ------------------------------------------------------------------
# probe(x, k) -> $v0 = rotate_left_32(x, k),  0 <= k <= 31
#   $a0 = x  (32-bit word)
#   $a1 = k  (0..31)
#
# Leaf routine: touches only caller-saved $t0-$t2 and $v0.
# $s0-$s7, $fp, $gp are never written; $sp is never modified, so the
# 8-byte-aligned stack and the caller return path ($ra) are intact.
# ------------------------------------------------------------------

    beq $a1, $zero, p_probe_zero      # k == 0 -> rotation is identity
    nop                               # branch delay slot

    li  $t0, 32
    sub $t0, $t0, $a1                 # $t0 = 32 - k   (range 1..31)

    sllv $t1, $a0, $a1                # $t1 = x << k
    srlv $t2, $a0, $t0                # $t2 = x >> (32 - k)   (logical)

    or  $v0, $t1, $t2                 # low 32 bits of the rotated word
    jr  $ra                           # back to caller
    nop                               # jump delay slot

p_probe_zero:
    move $v0, $a0                     # rotate by 0 returns x unchanged
    jr  $ra                           # back to caller
    nop                               # jump delay slot