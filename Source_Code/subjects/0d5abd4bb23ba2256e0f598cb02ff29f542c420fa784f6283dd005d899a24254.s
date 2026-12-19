probe:
# probe(x) -> smallest k >= 0 with 2^k >= x, for 1 <= x <= 0x7FFFFFFF
#
# Identity used:  k = 32 - clz(x-1)
#   let y = x-1 (y >= 0, y = 0 only when x = 1)
#   let p = index of the highest set bit of y  (p = 31 - clz(y))
#   then k = p + 1
#
# p is found with a 5-step binary search (shifts 16,8,4,2,1).
# Only caller-saved registers are used ($t0,$t1,$t3,$v0); $a0 is read only.
# $sp, $s0-$s7, $fp, $gp and $ra are never modified, so the 8-byte-aligned
# stack and the caller return path are left exactly as they were found.

    addiu $t0, $a0, -1          # y = x - 1
    li    $v0, 0                # x == 1  ->  k = 0
    beq   $t0, $zero, p_ret
    nop                         # delay slot

    li    $t1, 0                # p = 0

    srl   $t3, $t0, 16          # any bit at position >= 16 ?
    beq   $t3, $zero, p_b8
    nop
    move  $t0, $t3
    addiu $t1, $t1, 16

p_b8:
    srl   $t3, $t0, 8           # any bit at position >= 8 remaining ?
    beq   $t3, $zero, p_b4
    nop
    move  $t0, $t3
    addiu $t1, $t1, 8

p_b4:
    srl   $t3, $t0, 4
    beq   $t3, $zero, p_b2
    nop
    move  $t0, $t3
    addiu $t1, $t1, 4

p_b2:
    srl   $t3, $t0, 2
    beq   $t3, $zero, p_b1
    nop
    move  $t0, $t3
    addiu $t1, $t1, 2

p_b1:
    srl   $t3, $t0, 1
    beq   $t3, $zero, p_fin
    nop
    addiu $t1, $t1, 1

p_fin:
    addiu $v0, $t1, 1           # k = p + 1   (0 <= k <= 31)

p_ret:
    jr    $ra                   # return to caller
    nop                         # delay slot