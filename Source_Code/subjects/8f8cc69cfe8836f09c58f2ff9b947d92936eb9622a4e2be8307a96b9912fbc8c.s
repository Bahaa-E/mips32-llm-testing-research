probe:
# ---------------------------------------------------------------------------
# probe(x) : sign-extend the low 12 bits of x
#
#   in  : $a0 = x                     (32-bit word)
#   out : $v0 = low 32 result bits of the sign-extended value
#
#   preserves : $s0-$s7, $fp, $gp, $ra, and $sp (8-byte aligned in and out)
#   clobbers  : $t0-$t3, $a0-$a3, $v0-$v1   (caller-saved only)
#
#   No I/O, no syscalls, no static data, no coprocessor use.
# ---------------------------------------------------------------------------

        addiu   $sp, $sp, -16        # 16-byte frame: $sp stays 8-byte aligned
        sw      $ra, 12($sp)         # save caller return path
        sw      $a0, 8($sp)          # save x across the helper call

        lw      $a0, 8($sp)          # reload x into the argument register
        jal     p_signext12          # helper may trash caller-saved registers
        nop                          # explicit filler after control transfer

        lw      $ra, 12($sp)         # restore caller return path
        addiu   $sp, $sp, 16         # restore 8-byte-aligned stack pointer

        jr      $ra                  # return to caller
        nop                          # explicit filler after control transfer


# ---------------------------------------------------------------------------
# p_signext12 : private helper (never falls through, never reached by accident)
#
#   in  : $a0 = x
#   out : $v0 = sign-extended low 12 bits of x
#   clobbers : $t0 only
#
#   result = (x & 0xFFF) interpreted as a 12-bit signed quantity
#   done as: shift the 12-bit field up to bit 31, then arithmetic-shift down
# ---------------------------------------------------------------------------
p_signext12:
        sll     $t0, $a0, 20         # bits 11..0  ->  bits 31..20
        sra     $v0, $t0, 20         # arithmetic shift right = sign extension
        jr      $ra                  # back to probe
        nop                          # explicit filler after control transfer