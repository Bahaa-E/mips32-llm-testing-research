probe:
# ------------------------------------------------------------------
# probe : saturating signed 32-bit addition
#   in  : $a0 = x , $a1 = y   (32-bit words, two's complement)
#   out : $v0 = clamp(x + y, -2^31, 2^31-1)   (low 32 result bits)
#   clobbers : $t0-$t3 only  (caller-saved temporaries)
#   preserves : $s0-$s7, $fp, $gp, $sp (never written), $ra (used only
#               for the return), so the 8-byte-aligned stack frame of
#               the caller is left exactly as it was found.
# ------------------------------------------------------------------

        addu    $v0, $a0, $a1          # $v0 = x + y  (wrap-around low 32 bits)

        xor     $t0, $a0, $a1          # bit31 = 1  <=>  operands have different signs
        xor     $t1, $v0, $a0          # bit31 = 1  <=>  result sign differs from x's sign

        not     $t3, $t0               # bit31 = 1  <=>  operand signs were equal
        and     $t2, $t1, $t3          # bit31 = 1  <=>  signed overflow occurred

        bltz    $t2, p_.ovf            # sign bit set -> overflow, take slow path
        nop                            # explicit delay-slot filler

# ---- no overflow: the wrapped sum is already the correct value ----
p_.done:
        jr      $ra                    # return to caller
        nop                            # explicit delay-slot filler

# ---- overflow: pick the saturated endpoint ----
p_.ovf:
        bgez    $a0, p_.pos            # x >= 0 (and y >= 0) -> positive rail
        nop                            # explicit delay-slot filler

        # negative saturation: $v0 = 0x80000000
        lui     $v0, 0x8000
        j       p_.done
        nop                            # explicit delay-slot filler

p_.pos:
        # positive saturation: $v0 = 0x7FFFFFFF
        lui     $v0, 0x7FFF
        ori     $v0, $v0, 0xFFFF

        jr      $ra                    # return to caller
        nop                            # explicit delay-slot filler