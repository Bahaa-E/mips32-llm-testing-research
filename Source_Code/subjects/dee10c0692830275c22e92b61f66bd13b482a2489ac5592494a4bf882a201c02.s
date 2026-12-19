# =====================================================================
# probe : smallest k >= 0 such that 2^k >= x
#
# in    : $a0 = x   (32-bit word, 1 <= x <= 2147483647)
# out   : $v0 = k   (low 32 result bits; k is 0..31)
#
# clobbers : $t0, $t1  (caller-saved scratch only)
# preserves: $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra (return path)
#
# method   : walk p = 2^k upward from 1 while p < x; the first k that
#            satisfies 2^k >= x is the answer.  Since x <= 2^31-1 the
#            largest p ever formed is 2^31, so no 32-bit overflow.
# =====================================================================
probe:
        addiu   $sp, $sp, -8            # frame: keeps $sp 8-byte aligned
        sw      $ra, 4($sp)             # save caller return path

        li      $v0, 0                  # k = 0
        li      $t0, 1                  # p = 2^k = 1

p_probe_loop:
        sltu    $t1, $t0, $a0           # $t1 = (p < x) unsigned
        beq     $t1, $zero, p_probe_end # p >= x  ->  k is minimal
        nop                             # branch delay slot

        sll     $t0, $t0, 1             # p = p * 2
        addiu   $v0, $v0, 1             # k = k + 1
        j       p_probe_loop            # keep doubling
        nop                             # jump delay slot

p_probe_end:
        lw      $ra, 4($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # restore 8-byte-aligned stack
        jr      $ra                     # return to caller
        nop                             # jump delay slot