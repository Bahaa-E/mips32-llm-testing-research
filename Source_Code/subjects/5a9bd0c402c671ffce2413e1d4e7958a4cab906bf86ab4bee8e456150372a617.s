# ------------------------------------------------------------------
# probe : 32-bit left rotation of a 32-bit word
#   in   : $a0 = x   (32-bit word)
#          $a1 = k   (0 <= k <= 31)
#   out  : $v0 = ((x << k) | (x >> (32 - k)))  low 32 bits
#   clobbers : $t0-$t4 only (all caller-saved)
#   preserves : $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned $sp
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8            # 8-byte-aligned frame
        sw      $ra, 0($sp)             # save caller return path
        sw      $fp, 4($sp)             # defensive save of $fp

        andi    $t0, $a1, 0x1F          # k = k mod 32  -> 0..31
        beq     $t0, $zero, p_rot_zero  # k == 0 : rotation is identity
        nop                             # explicit delay-slot nop

        li      $t1, 32                 # constant 32
        subu    $t2, $t1, $t0           # n = 32 - k   (1..31)
        sllv    $t3, $a0, $t0           # hi = x << k
        srlv    $t4, $a0, $t2           # lo = x >> (32 - k)
        or      $v0, $t3, $t4           # result = hi | lo
        j       p_rot_done
        nop                             # explicit delay-slot nop

p_rot_zero:
        move    $v0, $a0                # rotate by 0 returns x unchanged

p_rot_done:
        lw      $fp, 4($sp)             # restore $fp
        lw      $ra, 0($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # restore 8-byte-aligned stack
        jr      $ra
        nop                             # explicit delay-slot nop