# ---------------------------------------------------------------
# probe:  $v0 = rotate_left_32($a0, $a1)      0 <= $a1 <= 31
#   $a0 = x (32-bit word)
#   $a1 = k (rotation count)
#   $v0 = low 32 bits of x rotated left by k
# Clobbers only caller-saved $t0-$t2 (plus $v0).
# $s0-$s7, $fp, $gp untouched; $sp and $ra restored.
# ---------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16              # 8-byte-aligned frame
        sw      $ra, 12($sp)               # save caller return path

        andi    $t0, $a1, 31               # k = k mod 32  (defensive)
        beq     $t0, $zero, p_zero         # k == 0 -> result is x
        nop                                # delay-slot nop

        # k in [1,31]:  rotl(x,k) = (x << k) | (x >> (32-k))
        li      $t1, 32
        subu    $t1, $t1, $t0              # n = 32 - k, in [1,31]
        sllv    $v0, $a0, $t0              # high part: x << k
        srlv    $t2, $a0, $t1              # low part : x >> n  (logical)
        or      $v0, $v0, $t2              # merge the two halves
        j       p_done
        nop                                # delay-slot nop

p_zero:
        move    $v0, $a0                   # rotate by 0 is identity

p_done:
        lw      $ra, 12($sp)               # restore caller return path
        addiu   $sp, $sp, 16               # restore 8-byte-aligned stack
        jr      $ra
        nop                                # delay-slot nop