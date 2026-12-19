probe:
# ---------------------------------------------------------------------------
# probe(a0, a1) -> v0 = saturating signed 32-bit sum of a0 and a1
#   overflow up  -> 0x7FFFFFFF
#   overflow down-> 0x80000000
#   otherwise    -> low 32 bits of the true sum
# Clobbers only caller-saved $t0-$t2 (plus $v0 result).
# $s0-$s7, $fp, $gp untouched from the caller's point of view.
# ---------------------------------------------------------------------------
        addiu   $sp, $sp, -16              # 16 bytes keeps $sp 8-byte aligned
        sw      $ra, 12($sp)               # save caller return path
        sw      $s0,  8($sp)               # save callee-saved scratch
        sw      $s1,  4($sp)               # save callee-saved scratch

        move    $s0, $a0                   # x
        move    $s1, $a1                   # y

        addu    $t0, $s0, $s1              # raw wrapping 32-bit sum
        xor     $t1, $s0, $t0              # sign of sum differs from x?
        xor     $t2, $s1, $t0              # sign of sum differs from y?
        or      $t1, $t1, $t2              # high bit set  <=>  signed overflow
        bgez    $t1, p_no_ovf              # no overflow: result is exact
        nop                                # branch delay slot

        bgez    $s0, p_pos_sat             # overflow: sign of x picks the rail
        nop                                # branch delay slot

        lui     $v0, 0x8000                # negative rail = 0x80000000
        j       p_ret
        nop                                # jump delay slot

p_pos_sat:
        lui     $v0, 0x7FFF
        ori     $v0, $v0, 0xFFFF           # positive rail = 0x7FFFFFFF
        j       p_ret
        nop                                # jump delay slot

p_no_ovf:
        move    $v0, $t0                   # exact low 32 bits

p_ret:
        lw      $s1,  4($sp)               # restore callee-saved scratch
        lw      $s0,  8($sp)
        lw      $ra, 12($sp)               # restore caller return path
        addiu   $sp, $sp, 16               # pop frame, alignment restored
        jr      $ra
        nop                                # jump delay slot