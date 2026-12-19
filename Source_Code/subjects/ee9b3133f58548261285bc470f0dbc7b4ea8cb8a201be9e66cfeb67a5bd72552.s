# ---------------------------------------------------------------------------
# probe -- sum the positive elements of a read-only word array, mod 2^32
#
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum of max(0, item) over all items
#
#   Each element is handed to the supplied helper `positive` exactly once,
#   in $a0, whose $v0 result is max(0, item).
#
#   Only caller-saved registers are used, so $s0-$s7, $fp and $gp are
#   preserved.  The frame is 24 bytes, so $sp stays 8-byte aligned and is
#   restored before returning through $ra.
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24          # frame: sum, index, base, length, $ra
        sw      $ra,  20($sp)          # save caller return path
        sw      $a0,  12($sp)          # save array base (read-only source)
        sw      $a1,  16($sp)          # save array length
        sw      $zero, 0($sp)          # sum   = 0
        sw      $zero, 4($sp)          # index = 0

p_probe_loop:
        lw      $t0,  4($sp)           # i
        lw      $t1, 16($sp)           # n
        slt     $t2, $t0, $t1          # i < n ?
        beq     $t2, $zero, p_probe_done
        nop                            # delay slot

        lw      $t3, 12($sp)           # base
        sll     $t4, $t0, 2            # i * 4
        addu    $t3, $t3, $t4          # &array[i]
        lw      $a0, 0($t3)            # item (signed word)
        jal     positive               # $v0 = max(0, item)
        nop                            # delay slot

        lw      $t3,  0($sp)           # running sum
        addu    $t3, $t3, $v0          # accumulate, wraps mod 2^32
        sw      $t3,  0($sp)

        lw      $t0,  4($sp)           # i
        addiu   $t0, $t0, 1
        sw      $t0,  4($sp)
        j       p_probe_loop
        nop                            # delay slot

p_probe_done:
        lw      $v0,  0($sp)           # low 32 bits of the total
        lw      $ra, 20($sp)           # restore return address
        addiu   $sp, $sp, 24           # restore 8-byte-aligned stack
        jr      $ra
        nop                            # delay slot