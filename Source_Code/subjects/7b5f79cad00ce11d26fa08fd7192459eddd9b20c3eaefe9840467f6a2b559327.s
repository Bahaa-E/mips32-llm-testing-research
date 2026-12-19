probe:
# -------------------------------------------------------------------------
# probe : sum of magnitudes of a read-only word array, modulo 2^32
#
#   in : $a0 = base address of the word array (never written)
#        $a1 = element count, 0 .. 16
#        $a2 = address of the supplied magnitude helper
#              helper contract: item in $a0, unsigned |item| in $v0
#   out: $v0 = low 32 bits of the accumulated sum of magnitudes
#
#   keeps: $s0-$s7, $fp, $gp untouched (only $s0-$s3 used, all saved)
#          $sp restored to its 8-byte-aligned entry value
#          $ra restored, return via jr $ra
#   the helper is free to trash caller-saved regs ($v1, $a0-$a3, $t0-$t9,
#   $ra); the accumulator and cursors live in callee-saved $s registers.
# -------------------------------------------------------------------------

        addiu   $sp, $sp, -24          # 24 bytes -> $sp stays 8-byte aligned
        sw      $ra, 20($sp)           # jalr will overwrite $ra
        sw      $s3, 16($sp)
        sw      $s2, 12($sp)
        sw      $s1, 8($sp)
        sw      $s0, 4($sp)
                                        # 0($sp) is alignment padding

        li      $s0, 0                  # running total (wraps mod 2^32)
        move    $s1, $a0                # cursor into the array
        move    $s3, $a2                # magnitude helper address
        sll     $s2, $a1, 2             # byte size of the array
        addu    $s2, $s1, $s2           # one-past-the-end cursor

p_probe_loop:
        beq     $s1, $s2, p_probe_done  # length 0 falls straight through
        nop

        lw      $a0, 0($s1)             # next signed element (-2^31..2^31-1)
        addiu   $s1, $s1, 4
        jalr    $s3                     # exactly one call per item
        nop                             # helper returns |item| in $v0

        addu    $s0, $s0, $v0           # unsigned add, low 32 bits kept
        j       p_probe_loop
        nop

p_probe_done:
        move    $v0, $s0                # result

        lw      $s0, 4($sp)
        lw      $s1, 8($sp)
        lw      $s2, 12($sp)
        lw      $s3, 16($sp)
        lw      $ra, 20($sp)
        addiu   $sp, $sp, 24            # stack back to 8-byte-aligned entry
        jr      $ra
        nop