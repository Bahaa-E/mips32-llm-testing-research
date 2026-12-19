# =================================================================
#  probe  --  sign-extend the low 12 bits of its scalar argument
#
#  Entry contract
#     $a0 = x          (32-bit word, the scalar argument)
#
#  Exit contract
#     $v0 = sign_extend_12( x[11:0] )   (low 32 result bits)
#
#  Clobbers only caller-saved registers: $a0, $t0, $t1, $v0, $at
#  Preserves: $s0-$s7, $fp, $gp, and $sp (kept 8-byte aligned)
#  No I/O, no syscalls, no static data, no coprocessor state.
# =================================================================

probe:
    # ---- prologue: 8-byte aligned frame, save the return path ----
    addiu   $sp, $sp, -8          # -8 keeps the 8-byte alignment
    sw      $ra, 4($sp)           # save caller return address

    # ---- $a0 already holds x; call the private helper ----
    jal     p_sext12              # helper: $a0 -> $v0
    nop                           # explicit delay-slot filler

    # ---- $v0 already carries the low 32 result bits ----

    # ---- epilogue: restore return path and stack ----
    lw      $ra, 4($sp)           # reload caller return address
    addiu   $sp, $sp, 8           # undo the frame (alignment restored)
    jr      $ra                   # back to the caller
    nop                           # explicit delay-slot filler


# -----------------------------------------------------------------
#  p_sext12 : private helper
#     in : $a0 = x
#     out: $v0 = sign-extended 12-bit field of $a0
#     clobbers: $t0, $t1 (caller-saved scratch)
#     uses no callee-saved register, so $s0-$s7/$fp/$gp are untouched
# -----------------------------------------------------------------
p_sext12:
    li      $t0, 0x0FFF           # mask for the low 12 bits
    and     $t1, $a0, $t0         # $t1 = x[11:0]  (zero filled above)

    # Sign extension by rotate-free shift pair:
    #   push bit 11 into bit 31, then arithmetic-shift it back down
    sll     $t1, $t1, 20          # bit 11 -> bit 31 (sign position)
    sra     $t1, $t1, 20          # arithmetic fill of bits [31:12]

    move    $v0, $t1              # low 32 result bits
    jr      $ra                   # return to probe
    nop                           # explicit delay-slot filler