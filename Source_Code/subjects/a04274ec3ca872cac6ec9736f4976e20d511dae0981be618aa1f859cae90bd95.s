# ---------------------------------------------------------------------------
# probe - saturating signed 32-bit addition
#
#   in   : $a0, $a1   (32-bit signed words)
#   out  : $v0        (low 32 bits of a0+a1, clamped to 0x80000000..0x7FFFFFFF)
#
#   clobbers : $t0, $t1, $t2   (caller-saved temporaries only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp
#             ($sp is never written, so the 8-byte-aligned stack frame of the
#              caller is left exactly as it was found; $ra is only branched to)
#
#   overflow test: signed overflow happens iff the operand signs agree AND the
#   result sign differs from that common sign.
#       t0 = a0 ^ a1   -> bit31 = 1 means signs differ (no overflow possible)
#       t1 = a0 ^ sum  -> bit31 = 1 means result sign differs from a0
#       t2 = ~t0 & t1  -> bit31 = 1 means signed overflow occurred
# ---------------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1          # raw low-32 sum (addu never traps)
        xor     $t0, $a0, $a1          # operand sign comparison
        xor     $t1, $a0, $v0          # result-vs-operand sign comparison
        not     $t0, $t0               # bit31 = 1 <=> operand signs agree
        and     $t2, $t0, $t1          # bit31 = 1 <=> signed overflow
        bgez    $t2, p_probe_ret       # no overflow: raw sum is the answer
        nop
        bgez    $a0, p_probe_hi        # overflow with equal, non-negative signs
        nop
        lui     $v0, 0x8000            # negative saturation: 0x80000000
        jr      $ra
        nop
p_probe_hi:
        li      $v0, 0x7FFFFFFF        # positive saturation: 0x7FFFFFFF
        jr      $ra
        nop
p_probe_ret:
        jr      $ra                    # return to caller, $v0 already set
        nop