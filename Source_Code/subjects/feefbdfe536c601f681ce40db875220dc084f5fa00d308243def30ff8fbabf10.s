# ------------------------------------------------------------------
# probe : largest a[i]-a[j] over i<j, or 0 if none is positive
#   in : $a0 = word array base (read only), $a1 = length (0..16)
#   out: $v0 = low 32 bits of the answer
#   uses: $s0..$s3 (saved/restored), only caller-saved temps otherwise
#   frame: 24 bytes -> keeps $sp on an 8-byte boundary
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24          # 24 is a multiple of 8
        sw      $ra, 20($sp)
        sw      $s3, 16($sp)
        sw      $s2, 12($sp)
        sw      $s1, 8($sp)
        sw      $s0, 4($sp)

        move    $s0, $a0               # $s0 = array base
        move    $s1, $a1               # $s1 = length
        li      $s3, 0                 # $s3 = best (0 = "no positive pair")

        slti    $t0, $s1, 2            # length < 2 ?  (no pair at all)
        bne     $t0, $zero, p_ret      # yes -> answer stays 0
        nop

        li      $s2, 0                 # i = 0
p_outer:
        addiu   $t0, $s2, 1            # i+1
        slt     $t1, $t0, $s1          # i+1 < length ?
        beq     $t1, $zero, p_ret      # no j left -> done
        nop

        sll     $t2, $s2, 2            # 4*i
        add     $t3, $s0, $t2
        lw      $t4, 0($t3)            # $t4 = a[i]
        addiu   $t5, $s2, 1            # j = i+1

p_inner:
        sll     $t6, $t5, 2            # 4*j
        add     $t7, $s0, $t6
        lw      $t8, 0($t7)            # $t8 = a[j]
        sub     $t9, $t4, $t8          # $t9 = a[i] - a[j]
        ble     $t9, $s3, p_next       # not better -> skip
        nop
        move    $s3, $t9               # best = a[i] - a[j]
p_next:
        addiu   $t5, $t5, 1            # j++
        slt     $t0, $t5, $s1          # j < length ?
        bne     $t0, $zero, p_inner    # keep scanning this i
        nop

        addiu   $s2, $s2, 1            # i++
        j       p_outer
        nop

p_ret:
        move    $v0, $s3               # result (0 when nothing positive)
        lw      $ra, 20($sp)
        lw      $s3, 16($sp)
        lw      $s2, 12($sp)
        lw      $s1, 8($sp)
        lw      $s0, 4($sp)
        addiu   $sp, $sp, 24           # restore 8-byte-aligned stack
        jr      $ra
        nop