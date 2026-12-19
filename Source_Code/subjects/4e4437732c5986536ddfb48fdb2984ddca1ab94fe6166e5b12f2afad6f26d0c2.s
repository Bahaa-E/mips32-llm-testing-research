probe:
# ---------------------------------------------------------------------
# probe : smallest k such that 2^k >= x        (1 <= x <= 0x7FFFFFFF)
#
#   in  : $a0 = x            (32-bit word, unsigned value 1..2147483647)
#   out : $v0 = k            (0 <= k <= 31, low 32 result bits)
#
#   Method: walk t = 2^k upward from 1 until t >= x, counting the steps.
#   Unsigned compare is used so that t = 0x80000000 (reached for
#   x = 0x80000000-1 ... 0x7FFFFFFF) is handled correctly; t never
#   overflows 32 bits because the loop stops at 2^31.
#
#   Registers: only caller-saved $t0/$t1 are clobbered.
#   $s0-$s7, $fp, $gp are never written, $sp is never touched (so the
#   8-byte stack alignment is preserved) and $ra is only read, so the
#   caller return path is intact.  No I/O, no syscalls, no static data.
# ---------------------------------------------------------------------

        li      $v0, 0               # k = 0
        li      $t0, 1               # t = 2^k = 1

p_probe_loop:
        sltu    $t1, $t0, $a0        # t1 = (t < x) ? 1 : 0   unsigned
        beq     $t1, $zero, p_probe_done
        nop                          # branch delay slot

        sll     $t0, $t0, 1          # t = 2*t   (max 0x80000000)
        addiu   $v0, $v0, 1          # k = k + 1
        j       p_probe_loop
        nop                          # jump delay slot

p_probe_done:
        jr      $ra                  # return k in $v0
        nop                          # return delay slot