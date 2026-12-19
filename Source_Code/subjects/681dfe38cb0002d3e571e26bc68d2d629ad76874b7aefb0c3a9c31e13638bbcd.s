# ---------------------------------------------------------------------------
# probe: saturating signed 32-bit addition
#   in :  $a0 = operand A (32-bit word, signed)
#         $a1 = operand B (32-bit word, signed)
#   out:  $v0 = low 32 bits of (A + B), clamped to [0x80000000, 0x7FFFFFFF]
#   clobbers caller-saved: $t0-$t4, $v0 (plus branch/jump targets)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16         # 16 bytes keeps $sp 8-byte aligned
        sw      $ra, 12($sp)          # save caller return path
        sw      $fp,  8($sp)          # save frame pointer
        addu    $fp, $sp, $zero       # establish frame pointer

        # ---- raw sum (addu: no overflow trap, gives low 32 bits) ----------
        addu    $v0, $a0, $a1

        # ---- signed overflow detection ------------------------------------
        # overflow <=> sign(A) == sign(B)  AND  sign(sum) != sign(A)
        srl     $t0, $a0, 31          # sign bit of A
        srl     $t1, $a1, 31          # sign bit of B
        srl     $t2, $v0, 31          # sign bit of raw sum
        xor     $t3, $t0, $t1         # 0 => operands share the same sign
        xori    $t3, $t3, 1           # 1 => operands share the same sign
        xor     $t4, $t0, $t2         # 1 => result sign differs from A
        and     $t3, $t3, $t4         # $t3 = 1 => signed overflow occurred

        beq     $t3, $zero, p_probe_ret   # no overflow: keep raw sum
        nop                              # explicit delay-slot nop

        # ---- saturate ------------------------------------------------------
        bne     $t0, $zero, p_probe_neg   # A was negative -> clamp low
        nop                              # explicit delay-slot nop

        lui     $v0, 0x7FFF           # positive saturation: 0x7FFFFFFF
        ori     $v0, $v0, 0xFFFF
        j       p_probe_ret
        nop                              # explicit delay-slot nop

p_probe_neg:
        lui     $v0, 0x8000           # negative saturation: 0x80000000

p_probe_ret:
        lw      $fp,  8($sp)          # restore frame pointer
        lw      $ra, 12($sp)          # restore caller return path
        addiu   $sp, $sp, 16          # restore 8-byte-aligned stack
        jr      $ra                   # return to caller
        nop                              # explicit delay-slot nop