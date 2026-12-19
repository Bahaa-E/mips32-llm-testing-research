# =====================================================================
# probe : sign-extend the low 12 bits of its scalar argument
#
#   entry : $a0 = x            (32-bit word)
#   exit  : $v0 = sext(x[11:0]) (low 32 result bits)
#
#   preserves : $s0-$s7, $fp, $gp, $ra, $sp (8-byte aligned on return)
#   clobbers  : caller-saved only ($a0-$a3, $t0-$t9, $v0-$v1, $at)
#   no I/O, no syscalls, no static data, no coprocessor use
# =====================================================================

probe:
        addiu   $sp, $sp, -8          # open 8-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 4($sp)           # save caller return path
        sw      $a0, 0($sp)           # keep a copy of x inside the frame
        lw      $a0, 0($sp)           # helper argument slot <- x
        jal     p_sext12              # $v0 <- sign-extended low 12 bits of x
        nop                           # explicit filler after control transfer
        lw      $ra, 4($sp)           # restore caller return path
        addiu   $sp, $sp, 8           # close frame, $sp back to 8-byte alignment
        jr      $ra                   # hand control back to the caller
        nop                           # explicit filler after control transfer

# ---------------------------------------------------------------------
# p_sext12 : private helper (leaf, uses no stack, no callee-saved regs)
#
#   in  : $a0 = x
#   out : $v0 = sign_extend(x[11:0])
#   may destroy any caller-saved register
# ---------------------------------------------------------------------
p_sext12:
        sll     $v0, $a0, 20          # bits 11..0  ->  bits 31..20
        sra     $v0, $v0, 20          # arithmetic fill replicates bit 11 (sign)
        jr      $ra                   # return to probe
        nop                           # explicit filler after control transfer