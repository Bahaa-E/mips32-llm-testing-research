# ---------------------------------------------------------------------------
# probe: unsigned absolute difference of the signed 32-bit words in $a0, $a1
#
#   $v0 = |x - y|   (low 32 result bits, unsigned magnitude)
#
# Register policy:
#   * Only caller-saved temporaries ($t0) and the return value ($v0) are
#     touched, so $s0-$s7, $fp and $gp are preserved automatically.
#   * $sp is never modified, so the caller's 8-byte-aligned stack frame is
#     left exactly as it was found (no prologue/epilogue needed).
#   * The return path is the standard jr $ra + delay-slot nop.
#   * No syscalls, no I/O, no static data, no coprocessor use.
# ---------------------------------------------------------------------------
probe:
        subu    $v0, $a0, $a1          # $v0 = x - y  (low 32 bits, wraps)

        sra     $t0, $v0, 31           # $t0 = 0xFFFFFFFF if (x-y) < 0 else 0

        xor     $v0, $v0, $t0          # conditional bitwise complement
        subu    $v0, $v0, $t0          # conditional +1  =>  |x - y|
                                      #   negative: (~d) - (-1) = -d
                                      #   non-neg :  d - 0 = d
                                      #   d = 0x80000000 maps to 0x80000000,
                                      #   which is the correct low 32 bits.

        jr      $ra                    # return to caller
        nop                            # explicit delay-slot nop