probe:                                          # $a0 = word-array base (read-only), $a1 = length (0..16)
        addiu   $sp, $sp, -16                   # 8-byte-aligned frame (16 bytes keeps $sp 8-byte aligned)
        sw      $ra, 12($sp)                    # save caller return path (helper will use $ra)
        move    $t0, $a0                        # $t0 = cursor into the array
        move    $t1, $a1                        # $t1 = elements remaining
        move    $v0, $zero                      # $v0 = running sum, low 32 bits
        beq     $t1, $zero, p_probe_done        # length 0 -> result is 0
        nop                                     # explicit nop in branch delay slot

p_probe_loop:
        jal     p_probe_step                    # $v0 += word at $t0 (helper may clobber $t2, $ra)
        nop                                     # explicit nop in jump delay slot
        addiu   $t0, $t0, 4                     # advance to next word
        addiu   $t1, $t1, -1                    # one element consumed
        bne     $t1, $zero, p_probe_loop        # more elements left?
        nop                                     # explicit nop in branch delay slot

p_probe_done:
        lw      $ra, 12($sp)                    # restore caller return path
        addiu   $sp, $sp, 16                    # restore 8-byte-aligned stack pointer
        jr      $ra                             # return with low 32 result bits in $v0
        nop                                     # explicit nop in jump delay slot

p_probe_step:                                   # helper: touches only caller-saved $t2, $v0, $ra
        lw      $t2, 0($t0)                     # load element (signed value; bit pattern is what matters)
        addu    $v0, $v0, $t2                   # unsigned add == sum modulo 2^32
        jr      $ra                             # back to probe
        nop                                     # explicit nop in jump delay slot