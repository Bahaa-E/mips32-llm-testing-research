probe:
# ------------------------------------------------------------------
# probe: signed median of three 32-bit words
#   in :  $a0, $a1, $a2   (32-bit words, signed comparison)
#   out:  $v0             (low 32 result bits)
#   clobbers only caller-saved $t0-$t3
#   $s0-$s7, $fp, $gp untouched; $sp restored to entry value
#   identity used: median = a0 + a1 + a2 - min - max   (mod 2^32)
# ------------------------------------------------------------------
        addiu   $sp, $sp, -8             # 8-byte aligned frame
        sw      $ra, 0($sp)              # keep caller return path

        move    $t0, $a0                 # $t0 = running minimum
        move    $t1, $a0                 # $t1 = running maximum

        move    $t2, $a1                 # ---- fold $a1 into min/max
        slt     $t3, $t0, $t2            # $t3 = 1 if min < a1
        beq     $t3, $zero, p_min_a1
        nop
        move    $t0, $t2
p_min_a1:
        slt     $t3, $t1, $t2            # $t3 = 1 if max < a1
        beq     $t3, $zero, p_max_a1
        nop
        move    $t1, $t2
p_max_a1:
        move    $t2, $a2                 # ---- fold $a2 into min/max
        slt     $t3, $t0, $t2
        beq     $t3, $zero, p_min_a2
        nop
        move    $t0, $t2
p_min_a2:
        slt     $t3, $t1, $t2
        beq     $t3, $zero, p_max_a2
        nop
        move    $t1, $t2
p_max_a2:
        add     $v0, $a0, $a1            # partial sum
        add     $v0, $v0, $a2            # sum of the three words
        sub     $v0, $v0, $t0            # sum - min
        sub     $v0, $v0, $t1            # sum - min - max = median

        lw      $ra, 0($sp)              # restore return path
        addiu   $sp, $sp, 8              # stack back to entry value
        jr      $ra
        nop