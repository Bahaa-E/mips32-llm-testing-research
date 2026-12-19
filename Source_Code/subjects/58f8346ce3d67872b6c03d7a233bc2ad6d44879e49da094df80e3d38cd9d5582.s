probe:
# ---------------------------------------------------------------------
# probe(x):  x in $a0  ->  $v0 = sign-extended low 12 bits of x
#
#   result = (int32_t)(int12_t)(x & 0x00000FFF)
#
# Uses only caller-saved registers plus a saved $ra, so $s0-$s7, $fp
# and $gp are never touched.  The frame is 16 bytes, so $sp keeps its
# 8-byte alignment on entry and on exit.
# ---------------------------------------------------------------------
    addiu $sp, $sp, -16          # 16-byte frame: $sp stays 8-byte aligned
    sw    $ra, 12($sp)           # save caller return path
    sw    $a0,  8($sp)           # stash argument x

    lw    $a0,  8($sp)           # reload x into the helper's argument slot
    jal   p_probe_sext12         # helper may clobber caller-saved registers
    nop                          # explicit nop after control transfer

    move  $v0, $v1               # low 32 result bits -> $v0

    lw    $ra, 12($sp)           # restore caller return path
    addiu $sp, $sp, 16           # restore 8-byte-aligned stack
    jr    $ra                    # back to caller
    nop                          # explicit nop after control transfer


# ---------------------------------------------------------------------
# p_probe_sext12:  in $a0 = x, out $v1 = sign-extended bits [11:0] of x
# Clobbers only $v1 (caller-saved).
# ---------------------------------------------------------------------
p_probe_sext12:
    andi  $v1, $a0, 0x0FFF       # isolate low 12 bits (zero-extended)
    sll   $v1, $v1, 20           # move bit 11 into bit 31 (sign position)
    sra   $v1, $v1, 20           # arithmetic shift: sign-fill bits [31:12]
    jr    $ra                    # return to probe
    nop                          # explicit nop after control transfer