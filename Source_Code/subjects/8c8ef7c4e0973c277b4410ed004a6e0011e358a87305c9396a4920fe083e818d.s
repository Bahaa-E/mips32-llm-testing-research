# ------------------------------------------------------------------
# probe : saturating signed 32-bit addition
#   in  : $a0, $a1  (32-bit words, two's complement)
#   out : $v0       (low 32 bits of clamp(a0 + a1, -2^31, 2^31-1))
#   clobbers : $v0, $t0, $t1, $t2   (caller-saved only)
#   preserves : $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment intact)
# ------------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1         # raw low-32 sum, never traps
        xor     $t0, $a0, $a1         # MSB 0  <=>  operands share sign
        xor     $t1, $v0, $a0         # MSB 1  <=>  result sign != operand sign
        and     $t2, $t0, $t1         # MSB 1  <=>  signed overflow occurred
        bgez    $t2, p_no_ovf         # no overflow -> keep the sum
        nop
        bgez    $a0, p_pos_ovf        # operands negative -> clamp low
        nop
        lui     $v0, 0x8000           # $v0 = 0x80000000  (-2^31)
        j       p_ret
        nop
p_pos_ovf:
        lui     $v0, 0x7FFF           # $v0 = 0x7FFFFFFF  (+2^31-1)
        ori     $v0, $v0, 0xFFFF
p_ret:
        jr      $ra                   # caller return path, $ra untouched
        nop
p_no_ovf:
        jr      $ra                   # $sp and $fp still as on entry
        nop