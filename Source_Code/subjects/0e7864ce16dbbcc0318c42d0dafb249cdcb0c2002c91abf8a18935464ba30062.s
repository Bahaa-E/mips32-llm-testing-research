probe:
# ------------------------------------------------------------------
# probe : signed 32-bit saturating addition
#   in    : $a0, $a1   (32-bit words)
#   out   : $v0        = low 32 bits of (a0 + a1), clamped to
#                        0x7FFFFFFF on positive overflow,
#                        0x80000000 on negative overflow
#   clobbers : $t0, $t1, $t2 only (caller-saved)
#   preserves : $s0-$s7, $fp, $gp, and $sp (never touched, so the
#               caller's 8-byte alignment is already intact)
# ------------------------------------------------------------------
    addu  $t0, $a0, $a1          # t0 = raw wrapping 32-bit sum
    xor   $t1, $a0, $t0          # bit31 set <=> sum sign differs from a0
    xor   $t2, $a1, $t0          # bit31 set <=> sum sign differs from a1
    and   $t1, $t1, $t2          # bit31 set <=> signed overflow occurred
    bltz  $t1, p_probe_sat       # overflow -> clamp to a limit
     nop                         # branch delay slot

    # ---- result fits in 32 bits: return the plain sum ----
    move  $v0, $t0
    jr    $ra                    # back to caller
     nop                         # branch delay slot

p_probe_sat:
    # ---- overflow: a0 and a1 share a sign, so a0's sign picks the limit ----
    bgez  $a0, p_probe_hi        # a0 >= 0  =>  positive overflow
     nop                         # branch delay slot

    lui   $v0, 0x8000            # v0 = 0x80000000  (INT_MIN)
    j     p_probe_ret
     nop                         # branch delay slot

p_probe_hi:
    lui   $v0, 0x7FFF            # v0 = 0x7FFF0000
    ori   $v0, $v0, 0xFFFF       # v0 = 0x7FFFFFFF  (INT_MAX)

p_probe_ret:
    jr    $ra                    # back to caller
     nop                         # branch delay slot