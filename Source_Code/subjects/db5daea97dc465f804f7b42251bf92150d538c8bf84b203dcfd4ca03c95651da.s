probe:
# ---------------------------------------------------------------------
# probe($a0 = base, $a1 = n)  ->  $v0
#
# Counts every adjacent pair (a[i], a[i+1]), 0 <= i <= n-2, whose two
# elements have strictly opposite signs: (+,-) or (-,+).
# A zero element is signless, so it can never take part in a pair.
#
# n is 0..16, elements are full signed 32-bit words.
#
# Clobbers only caller-saved scratch: $v0, $t0-$t9.
# Preserves $s0-$s7, $fp, $gp, $ra and never touches $sp, so the
# 8-byte-aligned stack and the caller return path stay intact.
# ---------------------------------------------------------------------

        li      $v0, 0                    # running count = 0
        slti    $t0, $a1, 2               # n < 2 ?  (n = 0 or n = 1)
        bne     $t0, $zero, p_probe_ret   # no adjacent pair can exist
        nop                               # delay-slot filler

        move    $t1, $a0                  # $t1 -> &a[i]
        li      $t3, 0                    # i = 0
        addiu   $t4, $a1, -1              # $t4 = n-1 = number of pairs

p_probe_loop:
        slt     $t0, $t3, $t4             # i < n-1 ?
        beq     $t0, $zero, p_probe_ret   # every pair examined
        nop                               # delay-slot filler

        lw      $t5, 0($t1)               # x = a[i]
        lw      $t6, 4($t1)               # y = a[i+1]

        slti    $t7, $t5, 0               # negx = (x < 0)
        slti    $t8, $t5, 1               # (x <= 0)
        xori    $t8, $t8, 1               # posx = (x > 0)
        slti    $t9, $t6, 0               # negy = (y < 0)
        slti    $t2, $t6, 1               # (y <= 0)
        xori    $t2, $t2, 1               # posy = (y > 0)

        and     $t0, $t7, $t2             # negx AND posy  ->  (-,+)
        and     $t2, $t8, $t9             # posx AND negy  ->  (+,-)
        or      $t0, $t0, $t2             # opposite signs?
        addu    $v0, $v0, $t0             # count += 1 when true

        addiu   $t1, $t1, 4               # slide window to next pair
        addiu   $t3, $t3, 1               # i++
        j       p_probe_loop              # next iteration
        nop                               # delay-slot filler

p_probe_ret:
        jr      $ra                       # return; $sp untouched, still 8-byte aligned
        nop                               # delay-slot filler