probe:
# ---------------- prologue ----------------
    addiu   $sp, $sp, -16          # 16-byte (thus 8-byte aligned) frame
    nop
    sw      $ra, 12($sp)           # save caller return path
    sw      $fp,  8($sp)           # save frame pointer
    addiu   $fp, $sp, 8            # establish frame
    nop

# ---------------- body -------------------
# v0 = |x - y| : signed difference, unsigned magnitude, low 32 bits
    subu    $t0, $a0, $a1          # t0 = x - y (32-bit wraparound)
    nop
    slti    $t1, $t0, 0            # t1 = 1 if (x - y) < 0 as signed
    nop
    subu    $t2, $zero, $t0        # t2 = -(x - y)
    nop
    and     $t3, $t1, $t2          # t3 = 0xFFFFFFFF if negative else 0
    xor     $v0, $t0, $t3          # v0 = t0 ^ mask
    subu    $v0, $v0, $t3          # v0 = (t0 ^ mask) - mask == |x - y|
    nop
#   mask==0        -> v0 = t0            (non-negative case)
#   mask==0xFFFFFFFF -> v0 = ~t0 + 1 = -t0 (negative case; 0x80000000 maps to itself)

# ---------------- epilogue ---------------
    lw      $fp,  8($sp)           # restore frame pointer
    lw      $ra, 12($sp)           # restore return address
    addiu   $sp, $sp, 16           # restore 8-byte aligned stack
    nop
    jr      $ra                    # return to caller
    nop