# =====================================================================
# probe -- saturating signed 32-bit addition (MIPS32)
#
#   in :  $a0 = x          (32-bit two's-complement word)
#         $a1 = y          (32-bit two's-complement word)
#   out:  $v0 = low 32 bits of saturate(x + y)
#              0x7FFFFFFF  if x + y overflows in the positive direction
#              0x80000000  if x + y overflows in the negative direction
#              x + y       otherwise
#
#   uses only caller-saved temporaries ($t0-$t3) and $v0, so
#   $s0-$s7, $fp, $gp, $ra and $sp are left exactly as received;
#   no frame is pushed, therefore the 8-byte-aligned stack is intact.
#   Every control transfer is followed by an explicit nop delay slot.
# =====================================================================
probe:
        add     $t0, $a0, $a1         # tentative sum (may wrap)

        # ---- signed overflow test ------------------------------------
        # overflow  <=>  sign(x) == sign(y)  AND  sign(sum) != sign(x)
        xor     $t1, $a0, $a1         # bit31 == 0  <=>  x,y same sign
        srl     $t1, $t1, 31          # 1 if x,y have DIFFERENT signs
        xor     $t2, $t0, $a0         # bit31 == 1  <=>  sum sign != x sign
        srl     $t2, $t2, 31          # 1 if sum sign DIFFERS from x
        xori    $t1, $t1, 1           # 1 if x,y have the SAME sign
        and     $t3, $t1, $t2         # 1  <=>  signed overflow occurred
        # ---------------------------------------------------------------

        bne     $t3, $zero, p_.ovf    # overflow -> clamp
        nop                           #   delay slot

        move    $v0, $t0              # no overflow: exact low 32 bits
        j       p_.done
        nop                           #   delay slot

p_.ovf:
        bgez    $a0, p_.pos           # x >= 0  =>  both operands positive
        nop                           #   delay slot

        lui     $v0, 0x8000           # negative clamp: 0x80000000
        j       p_.done
        nop                           #   delay slot

p_.pos:
        lui     $v0, 0x7FFF           # positive clamp: 0x7FFFFFFF
        ori     $v0, $v0, 0xFFFF

p_.done:
        jr      $ra                   # return; $sp never modified
        nop                           #   delay slot