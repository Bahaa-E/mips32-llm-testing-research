probe:
# ---- prologue: keep 8-byte stack alignment, save callee-saved ----
        addiu   $sp, $sp, -24
        sw      $ra,  20($sp)
        sw      $fp,  16($sp)
        sw      $s3,  12($sp)
        sw      $s2,   8($sp)
        sw      $s1,   4($sp)
        sw      $s0,   0($sp)
        move    $fp, $sp

# ---- set up loop state in callee-saved regs (lowmul may clobber
#      all caller-saved registers, including $a0-$a3, $t0-$t9, $ra) ----
        move    $s0, $a0           # $s0 = current element address
        move    $s1, $a1           # $s1 = items remaining
        li      $s2, 0             # $s2 = one-based index counter
        li      $s3, 0             # $s3 = running sum, wraps mod 2^32

p_probe_loop:
        beq     $s1, $zero, p_probe_done
        nop                        # branch delay slot

        addiu   $s2, $s2, 1        # one-based index for this item
        lw      $a0, 0($s0)        # argument 0: the signed element
        move    $a1, $s2           # argument 1: one-based index
        jal     lowmul             # $v0 = low 32 bits of the product
        nop                        # jump delay slot

        add     $s3, $s3, $v0      # accumulate (natural 32-bit wrap)
        addiu   $s0, $s0, 4        # next word (read-only access only)
        addiu   $s1, $s1, -1       # one fewer item
        j       p_probe_loop
        nop                        # jump delay slot

p_probe_done:
        move    $v0, $s3           # low 32 result bits

# ---- epilogue: restore everything, return via caller's path ----
        lw      $s0,   0($sp)
        lw      $s1,   4($sp)
        lw      $s2,   8($sp)
        lw      $s3,  12($sp)
        lw      $fp,  16($sp)
        lw      $ra,  20($sp)
        addiu   $sp, $sp, 24       # back to the original 8-byte-aligned $sp
        jr      $ra
        nop                        # jump delay slot