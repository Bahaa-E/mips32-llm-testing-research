probe:
        addiu   $sp, $sp, -8              # 8-byte-aligned frame
        sw      $ra, 4($sp)               # save caller return path
        move    $t0, $a0                  # t0 = x (caller-saved scratch)
        jal     p_probe_signext12         # helper may clobber caller-saved regs
        nop                               # delay slot after control transfer
        move    $v0, $v0                  # low 32 result bits already in $v0
        lw      $ra, 4($sp)               # restore caller return path
        addiu   $sp, $sp, 8               # restore 8-byte-aligned stack
        jr      $ra                       # return to caller
        nop                               # delay slot after control transfer

p_probe_signext12:
        li      $t1, 0x00000FFF           # mask of low 12 bits
        and     $v0, $t0, $t1             # v0 = x & 0xFFF  (bits 11..0)
        sll     $v0, $v0, 20              # move bit 11 into bit 31
        sra     $v0, $v0, 20              # arithmetic fill of bits 31..12
        jr      $ra                       # back to probe
        nop                               # delay slot after control transfer