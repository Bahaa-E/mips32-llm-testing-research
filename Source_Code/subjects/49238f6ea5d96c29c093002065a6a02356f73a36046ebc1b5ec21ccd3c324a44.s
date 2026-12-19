# -----------------------------------------------------------------------------
# probe  --  return the sign extension of the low 12 bits of its argument
#
#   in :  $a0 = x          (32-bit word)
#   out:  $v0 = sext12(x)  (low 32 result bits)
#
#   clobbers only caller-saved registers ($a0-$a3, $t0-$t9, $v0-$v1).
#   $s0-$s7, $fp, $gp are never written, so they survive untouched.
#   $sp is restored to its entry value (kept 8-byte aligned) and $ra is
#   returned through, so the caller's return path is intact.
# -----------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16            # frame: 16 bytes -> $sp stays 8-byte aligned
        sw      $ra, 12($sp)             # save caller return path
        sw      $a0, 8($sp)              # keep x (helper may clobber caller-saved regs)

        move    $t0, $a0                 # x
        jal     p_probe_sext12           # $v0 = sext12($t0)
        nop                              # branch delay slot

        move    $v0, $v0                 # result already in $v0 (no-op, keeps intent clear)

        lw      $ra, 12($sp)             # restore caller return path
        addiu   $sp, $sp, 16             # restore 8-byte-aligned stack pointer
        jr      $ra                      # back to caller
        nop                              # branch delay slot


# -----------------------------------------------------------------------------
# p_probe_sext12  --  private helper
#   in :  $t0 = x
#   out:  $v0 = sign-extended low 12 bits of x
#   clobbers $t1, $t2, $v0 (all caller-saved)
# -----------------------------------------------------------------------------
p_probe_sext12:
        andi    $v0, $t0, 0x0FFF         # low 12 bits, zero-extended
        li      $t1, 0x0800              # bit 11 = sign bit of the 12-bit field
        and     $t2, $v0, $t1            # isolate that sign bit
        beq     $t2, $zero, p_probe_pos  # sign bit clear -> value already positive
        nop                              # branch delay slot

        lui     $t1, 0xFFFF              # 0xFFFF0000 : bits 31..16
        ori     $t1, $t1, 0xF000         # 0xFFFFF000 : bits 15..12 too
        or      $v0, $v0, $t1            # paint the sign into bits 31..12
        jr      $ra                      # return
        nop                              # branch delay slot

p_probe_pos:
        jr      $ra                      # return, $v0 already correct
        nop                              # branch delay slot