probe:
# ---------------------------------------------------------------------------
# probe :  smallest k >= 0 with 2^k >= x
#          in :  $a0 = x        (one 32-bit word, 1 <= x <= 0x7FFFFFFF)
#          out :  $v0 = k       (low 32 result bits, 0 <= k <= 31)
#          clobbers only $t0,$t1 (caller-saved)
#          keeps $s0-$s7, $fp, $gp, $ra and $sp (8-byte aligned throughout)
#          leaf body: no calls, no coprocessor, no static data, no syscalls
# ---------------------------------------------------------------------------
        addiu   $sp, $sp, -8            # prologue: $sp stays 8-byte aligned
        sw      $ra, 0($sp)             # save caller return path

        li      $t0, 1                  # $t0 = 2^k, seeded with k = 0
        li      $v0, 0                  # $v0 = k = 0

p_probe_loop:
        sltu    $t1, $t0, $a0           # $t1 = 1 while 2^k < x  (unsigned)
        beq     $t1, $zero, p_probe_exit
        nop                             # explicit branch delay slot

        sll     $t0, $t0, 1             # 2^(k+1); peaks at 0x80000000, no wrap
        addiu   $v0, $v0, 1             # k = k + 1
        j       p_probe_loop
        nop                             # explicit jump delay slot

p_probe_exit:
        lw      $ra, 0($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # restore 8-byte-aligned stack
        jr      $ra
        nop                             # explicit delay slot