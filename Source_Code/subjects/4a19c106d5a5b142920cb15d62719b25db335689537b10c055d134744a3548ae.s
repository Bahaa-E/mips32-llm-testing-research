probe:
# ---------------------------------------------------------------------------
# probe : smallest k with 2^k >= x
#   in  : $a0 = x          (32-bit word, 1 <= x <= 2147483647 = INT_MAX)
#   out : $v0 = k          (low 32 result bits; k is 0..31)
#
#   Identity used:  k = bit_length(x - 1) = 32 - clz(x - 1)
#       x = 1          -> n = 0          -> k = 0   (2^0 = 1 >= 1)
#       x = 2          -> n = 1          -> k = 1   (2^1 = 2 >= 2)
#       x = 3          -> n = 2 (10b)    -> k = 2   (2^2 = 4 >= 3)
#       x = 2147483647 -> n = 0x7FFFFFFE -> k = 31  (2^31 = 2147483648)
#
#   Register use: only caller-saved $t0 and $v0 are written.
#   $s0-$s7, $fp, $gp, $ra and $sp are never touched, and no stack frame is
#   created, so the caller's 8-byte-aligned stack and return path are left
#   exactly as they were found.  No I/O, no syscalls, no static data,
#   no coprocessor state, no helper routines.  Loop runs at most 31 times.
# ---------------------------------------------------------------------------
        addiu   $t0, $a0, -1         # $t0 = n = x - 1   (0 <= n <= 0x7FFFFFFE)
        move    $v0, $zero           # $v0 = k = 0

p_probe_shift:
        beq     $t0, $zero, p_probe_ret
        nop                          # branch delay slot: nothing to do
        srai    $t0, $t0, 1          # n >>= 1  (n >= 1 here, so sign is moot)
        addiu   $v0, $v0, 1          # k += 1  (one bit of n consumed)
        j       p_probe_shift
        nop                          # jump delay slot: nothing to do

p_probe_ret:
        jr      $ra                  # back to the caller
        nop                          # jump delay slot: nothing to do