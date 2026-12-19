# ---------------------------------------------------------------------------
# probe : sign-extend the low 12 bits of x
#
#   in   : $a0 = x            (32-bit word)
#   out  : $v0 = low 32 bits of sign_extend_12(x)
#
#   clobbers : $t0-$t3, $v0  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte aligned frame, fully restored)
#   return   : jr $ra with an explicit nop in the delay slot
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8            # 8-byte frame -> $sp stays doubleword aligned
        sw      $ra, 4($sp)             # save caller return path
        sw      $a0, 0($sp)             # save incoming argument (scratch copy)

        li      $t0, 0x0FFF             # mask for the low 12 bits
        and     $v0, $a0, $t0           # $v0 = x & 0x00000FFF  (unsigned 12-bit field)

        li      $t1, 0x0800             # bit 11 = sign bit of the 12-bit field
        and     $t2, $v0, $t1           # isolate that sign bit
        beq     $t2, $zero, p_probe_pos # sign bit clear -> value already correct
        nop                             # explicit branch delay slot

        # ---- negative case: replicate bit 11 into bits [31:12] ----
        lui     $t3, 0xFFFF             # $t3 = 0xFFFF0000
        ori     $t3, $t3, 0xF000        # $t3 = 0xFFFFF000
        or      $v0, $v0, $t3           # $v0 = 0xFFFFFxxx  (sign-extended)
        j       p_probe_end
        nop                             # explicit jump delay slot

p_probe_pos:
        # $v0 already holds 0x00000000..0x00000FFF, which is the
        # sign-extended form of a non-negative 12-bit value.
        nop

p_probe_end:
        lw      $a0, 0($sp)             # restore saved argument
        lw      $ra, 4($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # restore 8-byte-aligned stack pointer
        jr      $ra                     # back to caller
        nop                             # explicit branch delay slot