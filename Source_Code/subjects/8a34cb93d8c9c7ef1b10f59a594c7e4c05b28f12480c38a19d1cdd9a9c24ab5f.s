# ---------------------------------------------------------------------------
# probe: sum the positive elements of a read-only word array, modulo 2^32.
#   in :  $a0 = base address of word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum of max(0, item) over all items
#   calls: positive  ($a0 = item  ->  $v0 = max(0, item))
#   clobbers: caller-saved registers only; $s0-$s7, $fp, $gp untouched.
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24         # 24-byte frame keeps $sp 8-byte aligned
        sw      $ra, 20($sp)          # save caller return path
        sw      $a0, 12($sp)          # save array base   (positive may clobber $a0)
        sw      $a1, 8($sp)           # save element count
        sw      $zero, 16($sp)        # unused filler slot
        sw      $zero, 4($sp)         # i   = 0
        sw      $zero, 0($sp)         # sum = 0

p_probe_test:
        lw      $t0, 4($sp)           # i      (reloaded: helpers may clobber $t*)
        lw      $t1, 8($sp)           # n
        slt     $t2, $t0, $t1         # i < n ?
        beq     $t2, $zero, p_probe_done
        nop                           # delay-slot nop after branch

        lw      $t3, 12($sp)          # base
        sll     $t4, $t0, 2           # i * 4
        addu    $t3, $t3, $t4         # &array[i]
        lw      $a0, 0($t3)           # item (signed word) -> argument register
        jal     positive              # $v0 = max(0, item)
        nop                           # delay-slot nop after jump

        lw      $t5, 0($sp)           # sum
        addu    $t5, $t5, $v0         # accumulate, wraps mod 2^32
        sw      $t5, 0($sp)
        lw      $t6, 4($sp)           # i
        addiu   $t6, $t6, 1
        sw      $t6, 4($sp)
        j       p_probe_test
        nop                           # delay-slot nop after jump

p_probe_done:
        lw      $v0, 0($sp)           # low 32 result bits (0 when n == 0)
        lw      $ra, 20($sp)          # restore return address
        addiu   $sp, $sp, 24          # restore 8-byte-aligned stack pointer
        jr      $ra
        nop                           # delay-slot nop after return jump