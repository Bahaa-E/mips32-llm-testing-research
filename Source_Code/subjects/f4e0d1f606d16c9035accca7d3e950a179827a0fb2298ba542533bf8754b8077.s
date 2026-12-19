probe:
# ------------------------------------------------------------------
# probe : sign-extend the low 12 bits of its argument
#
#   in  : $a0 = x            (32-bit word)
#   out : $v0 = low 32 result bits
#
#         $v0 = sign_extend_12( x )
#             = (x & 0x00000FFF) with bit 11 replicated into bits 11..31
#
#   frame : 16 bytes (multiple of 8) -> $sp stays 8-byte aligned
#   saved : $ra, $s0, $s1, $s2      ($s3-$s7, $fp, $gp never touched)
#   clobbered (caller-saved only) : $t0, $t1, $t2, $a0-$a3, $v0, $v1
# ------------------------------------------------------------------

    addiu   $sp, $sp, -16          # 16 is a multiple of 8: alignment kept
    sw      $ra,  12($sp)          # caller return path
    sw      $s0,   8($sp)
    sw      $s1,   4($sp)
    sw      $s2,   0($sp)

    # ---- $s0 = x & 0x00000FFF  (isolated low 12 bits) -------------
    li      $t0, 0x00000FFF
    and     $s0, $a0, $t0

    # ---- $s1 = bit 11 of x, i.e. the sign of the 12-bit field -----
    li      $t1, 0x00000800
    and     $s1, $s0, $t1

    beq     $s1, $zero, p_probe_nonneg
    nop                            # explicit delay-slot filler

    # negative field: paint bits 11..31 with ones
    li      $t2, 0xFFFFF000
    or      $s2, $s0, $t2
    j       p_probe_store
    nop                            # explicit delay-slot filler

p_probe_nonneg:
    # non-negative field: value is already correct
    move    $s2, $s0

p_probe_store:
    move    $v0, $s2               # return low 32 result bits

    # ---- epilogue: restore callee-saved state and the stack -------
    lw      $s2,   0($sp)
    lw      $s1,   4($sp)
    lw      $s0,   8($sp)
    lw      $ra,  12($sp)
    addiu   $sp, $sp, 16           # back to the 8-byte-aligned entry $sp
    jr      $ra
    nop                            # explicit delay-slot filler