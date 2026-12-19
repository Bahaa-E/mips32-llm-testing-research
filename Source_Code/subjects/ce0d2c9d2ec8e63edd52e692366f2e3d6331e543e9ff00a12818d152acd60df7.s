# ---------------------------------------------------------------------------
# probe -- sign-extend the low 12 bits of its argument
#
#   in  : $a0 = x            (32-bit word)
#   out : $v0 = sext12(x)    = (int32_t)(int16_t)(x & 0x00000FFF)
#
#   i.e. bits 0..11 of x are kept, bit 11 is replicated into bits 12..31.
#
#   clobbers : $t0-$t2, $a0-$a3, $v0-$v1  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned $sp
#   return   : jr $ra  (caller return path intact)
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16           # 16 is a multiple of 8 -> $sp stays 8-byte aligned
        sw      $ra, 12($sp)            # save caller return path
        sw      $a0, 8($sp)             # stash x across the helper call

        jal     p_probe_sext12          # helper may freely use caller-saved regs
        nop                             # explicit delay-slot nop after control transfer

        lw      $a0, 8($sp)             # (courtesy) hand the original x back untouched
        lw      $ra, 12($sp)            # restore caller return path
        addiu   $sp, $sp, 16            # restore the 8-byte-aligned stack

        jr      $ra                     # back to caller
        nop                             # explicit delay-slot nop after control transfer


# ---------------------------------------------------------------------------
# p_probe_sext12 -- internal helper
#   in  : $a0 = value
#   out : $v0 = sign-extended low 12 bits of $a0
#   uses: $t0, $t1, $t2 only (all caller-saved / scratch)
# ---------------------------------------------------------------------------
p_probe_sext12:
        andi    $t0, $a0, 0x0FFF        # isolate low 12 bits (zero-extended)
        li      $t1, 0x0800             # bit 11 mask = sign bit of the 12-bit field
        and     $t2, $t0, $t1           # test whether that sign bit is set
        beq     $t2, $zero, p_probe_sext12_pos
        nop                             # explicit delay-slot nop after control transfer

        # sign bit set: replicate it over bits 12..31
        sll     $t0, $t0, 20            # bit 11 -> bit 31
        sra     $t0, $t0, 20            # arithmetic shift fills bits 12..31 with the sign
        j       p_probe_sext12_done
        nop                             # explicit delay-slot nop after control transfer

p_probe_sext12_pos:
        # sign bit clear: value is already 0x000..0x7FF, nothing to do
        move    $t0, $t0                # keep the zero-extended 12-bit value

p_probe_sext12_done:
        move    $v0, $t0                # low 32 result bits
        jr      $ra                     # return to probe
        nop                             # explicit delay-slot nop after control transfer