probe:
    addiu   $sp, $sp, -16           # 8-byte-aligned frame
    sw      $ra, 12($sp)            # save caller return path
    sw      $fp, 8($sp)             # $fp must be preserved
                                    # $s0-$s7 and $gp are never touched

    move    $t0, $a0                # t0 = x  (caller-saved, free to clobber)
    jal     p_sext12                # t0 = sign-extended low 12 bits of x
    nop                             # delay slot

    move    $v0, $t0                # low 32 result bits

    lw      $fp, 8($sp)             # restore $fp
    lw      $ra, 12($sp)            # restore return address
    addiu   $sp, $sp, 16            # restore 8-byte-aligned stack
    jr      $ra
    nop                             # delay slot

p_sext12:
    # in:  $t0 = x
    # out: $t0 = sign_extend_12(x)
    sll     $t0, $t0, 20            # keep only bits [11:0], placed at [31:20]
    sra     $t0, $t0, 20            # arithmetic shift replicates bit 11
    jr      $ra
    nop                             # delay slot