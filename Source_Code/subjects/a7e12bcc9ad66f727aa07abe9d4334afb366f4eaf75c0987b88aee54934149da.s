probe:
# ------------------------------------------------------------------
# probe(x) -> smallest k >= 0 such that 2^k >= x      (1 <= x <= 0x7FFFFFFF)
#   in : $a0 = x  (32-bit word)
#   out: $v0 = k  (0 <= k <= 31, low 32 result bits)
#
#   Only caller-saved $t0-$t2 and $v0 are touched, so $s0-$s7, $fp,
#   $gp, $ra and the 8-byte-aligned stack are left exactly as found.
#   No frame is created, hence nothing to restore on the way out.
#
#   Method: iterate the cursor right until it is < 2, counting the
#   shifts -> $v0 = floor(log2(x)) = index of the highest set bit.
#   x is an exact power of two iff x & (x-1) == 0; in that case k is
#   already the answer, otherwise one more doubling is required.
# ------------------------------------------------------------------
    move  $t0, $a0              # $t0 = x (kept for the power-of-two test)
    move  $t1, $a0              # $t1 = shifting cursor
    li    $v0, 0                # k = 0

p_probe_shift:
    slti  $t2, $t1, 2           # $t2 = 1 when cursor < 2  -> done
    bne   $t2, $zero, p_probe_pow2
    nop                         # branch delay slot
    srli  $t1, $t1, 1           # cursor >>= 1
    addi  $v0, $v0, 1           # k++
    j     p_probe_shift
    nop                         # jump delay slot

p_probe_pow2:
    addi  $t2, $t0, -1          # $t2 = x - 1
    and   $t2, $t0, $t2         # zero <=> x is an exact power of two
    bne   $t2, $zero, p_probe_bump
    nop                         # branch delay slot
    jr    $ra                   # exact power of two: k already minimal
    nop                         # jump delay slot

p_probe_bump:
    addi  $v0, $v0, 1           # k = floor(log2(x)) + 1 = ceil(log2(x))
    jr    $ra                   # return to caller
    nop                         # jump delay slot