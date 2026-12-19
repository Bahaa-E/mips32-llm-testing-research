# =====================================================================
#  probe -- sum of magnitudes of a word array, modulo 2^32
#
#  Entry state:
#      $a0 = base address of a read-only word array
#      $a1 = element count (0 .. 16)
#      $a2 = address of the supplied magnitude helper
#            (called as: helper(item in $a0) -> unsigned value in $v0)
#
#  Exit state:
#      $v0 = low 32 bits of  sum(|array[i]|)   (0 when length == 0)
#
#  Preserved: $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra (return path)
#  Only caller-saved registers ($t0-$t9, $a0-$a3, $v0, $ra) are used;
#  every live value is re-loaded from the private stack frame, so the
#  magnitude helper may freely clobber caller-saved registers.
# =====================================================================

probe:
    addiu   $sp, $sp, -24          # 8-byte aligned private frame
    sw      $ra,  20($sp)          # save caller return path
    sw      $a0,   0($sp)          # slot 0 : array base
    sw      $a1,   4($sp)          # slot 1 : length
    sw      $a2,   8($sp)          # slot 2 : magnitude routine address
    sw      $zero, 12($sp)         # slot 3 : index i = 0
    sw      $zero, 16($sp)         # slot 4 : accumulator = 0

p_probe_loop:
    lw      $t0,  4($sp)           # length
    lw      $t1, 12($sp)           # i
    slt     $t2, $t1, $t0          # i < length ?
    beq     $t2, $zero, p_probe_done
    nop                            # explicit delay-slot filler

    lw      $t1, 12($sp)           # i
    lw      $t3,  0($sp)           # base
    sll     $t4, $t1, 2            # i * 4 (word offset)
    addu    $t3, $t3, $t4          # &array[i]
    lw      $a0, 0($t3)            # item -> argument register
    lw      $t5,  8($sp)           # magnitude routine
    jalr    $t5                    # exactly one call per item; $v0 = |item|
    nop                            # explicit delay-slot filler

    lw      $t1, 12($sp)           # i
    addiu   $t1, $t1, 1
    sw      $t1, 12($sp)           # i = i + 1
    lw      $t6, 16($sp)           # accumulator
    addu    $t6, $t6, $v0          # acc = acc + |item|  (wraps mod 2^32)
    sw      $t6, 16($sp)
    j       p_probe_loop
    nop                            # explicit delay-slot filler

p_probe_done:
    lw      $v0, 16($sp)           # low 32 bits of the sum
    lw      $ra, 20($sp)           # restore caller return path
    addiu   $sp, $sp, 24           # restore 8-byte aligned stack
    jr      $ra
    nop                            # explicit delay-slot filler