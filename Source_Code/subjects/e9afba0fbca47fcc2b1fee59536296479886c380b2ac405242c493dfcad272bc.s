# ------------------------------------------------------------------
# probe: sign-extend the low 12 bits of x
#   in :  $a0 = x   (32-bit word)
#   out:  $v0 = sign_extend(x[11:0])   (low 32 result bits)
#
# Clobbers only caller-saved $t0/$t1 (and $v0).
# $s0-$s7, $fp, $gp are never written, $sp is never modified,
# so the 8-byte-aligned stack and the caller's return path are
# preserved exactly as they were on entry.
# ------------------------------------------------------------------
probe:
        andi    $v0, $a0, 0x0FFF         # v0 = x[11:0], zero-extended
        andi    $t0, $v0, 0x0800         # isolate bit 11 (the sign bit)
        beq     $t0, $zero, p_ret        # bit 11 clear -> value already correct
        nop                              # branch delay slot

        lui     $t1, 0xFFFF              # t1 = 0xFFFF0000
        or      $v0, $v0, $t1            # fill bits [31:12] with 1s

p_ret:
        jr      $ra                      # return to caller
        nop                              # jump delay slot