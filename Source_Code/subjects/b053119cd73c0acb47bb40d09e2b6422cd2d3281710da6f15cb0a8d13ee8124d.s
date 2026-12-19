# ------------------------------------------------------------------
# probe : rotate $a0 (x) left by $a1 (k), 0 <= k <= 31
#         result (low 32 bits) returned in $v0
#
# clobbers only caller-saved: $a0-$a3, $t0-$t9, $v0-$v1, $at
# preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte aligned)
# ------------------------------------------------------------------

probe:
        addiu   $sp, $sp, -8          # open 8-byte aligned frame
        sw      $ra, 4($sp)           # save caller return path
        jal     p_probe_rot           # helper may use caller-saved regs
        nop                           # explicit nop after control transfer

        lw      $ra, 4($sp)           # restore return path
        addiu   $sp, $sp, 8           # restore 8-byte aligned stack
        jr      $ra                   # return to caller
        nop                           # explicit nop after control transfer


# ------------------------------------------------------------------
# p_probe_rot : in $a0 = x, $a1 = k  ->  out $v0 = rotl(x, k)
#               uses only caller-saved temporaries
# ------------------------------------------------------------------

p_probe_rot:
        move    $v0, $a0              # default: k == 0 -> identity
        beq     $a1, $zero, p_probe_done
        nop                           # explicit nop after control transfer

        li      $t0, 32               # $t0 = 32
        sub     $t0, $t0, $a1         # $t0 = 32 - k   (1..31)
        sllv    $t1, $a0, $a1         # $t1 = x << k        (high bits)
        srlv    $t2, $a0, $t0         # $t2 = x >> (32 - k) (low bits)
        or      $v0, $t1, $t2         # $v0 = (x << k) | (x >> (32 - k))

p_probe_done:
        jr      $ra                   # back to probe
        nop                           # explicit nop after control transfer