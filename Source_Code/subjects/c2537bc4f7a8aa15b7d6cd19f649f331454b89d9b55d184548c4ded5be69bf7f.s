probe:
# ------------------------------------------------------------------
# probe(a0, a1) -> v0 = saturating signed 32-bit sum of a0 + a1
#   result clamped to 0x7FFFFFFF (positive overflow)
#   result clamped to 0x80000000 (negative overflow)
# Only caller-saved temporaries ($t0-$t2) are used, so
# $s0-$s7, $fp and $gp are never written.
# ------------------------------------------------------------------

        # ---- prologue: keep $sp doubleword (8-byte) aligned ----
        addiu   $sp, $sp, -8           # 8 is a multiple of 8 -> alignment kept
        sw      $ra, 4($sp)            # save caller return path

        addu    $t0, $a0, $a1          # raw low-32-bit sum (no overflow trap)

        # signed overflow <=> operands have the same sign AND
        #                      the sum has a different sign
        xor     $t1, $a0, $a1          # bit31 set iff sign(a0) <> sign(a1)
        xor     $t2, $a0, $t0          # bit31 set iff sign(a0) <> sign(sum)
        and     $t1, $t1, $t2          # non-zero  <=>  signed overflow occurred

        beq     $t1, $zero, p_probe_nosat
        nop                            # delay slot after branch

        # ---- saturating path: direction = common sign of operands ----
        bgez    $a0, p_probe_pos       # a0 >= 0  =>  positive overflow
        nop                            # delay slot after branch

        lui     $v0, 0x8000            # v0 = 0x80000000  (-2147483648)
        j       p_probe_done
        nop                            # delay slot after jump

p_probe_pos:
        lui     $v0, 0x7FFF            # v0 = 0x7FFF0000
        ori     $v0, $v0, 0xFFFF       # v0 = 0x7FFFFFFF  ( 2147483647)
        j       p_probe_done
        nop                            # delay slot after jump

p_probe_nosat:
        move    $v0, $t0               # no overflow: exact low 32 bits

p_probe_done:
        # ---- epilogue: restore stack and return path ----
        lw      $ra, 4($sp)            # restore caller return address
        addiu   $sp, $sp, 8            # restore 8-byte-aligned stack pointer
        jr      $ra
        nop                            # delay slot after jump register