probe:
        addiu   $sp, $sp, -16           # frame: base, remaining, acc, $ra (16 is 8-aligned)
        sw      $ra, 12($sp)            # keep the caller return path
        sw      $a0, 0($sp)             # stash read-only array base
        sw      $a1, 4($sp)             # stash element count (0..16)
        sw      $zero, 8($sp)           # accumulator := 0

p_loop:
        lw      $t1, 4($sp)             # remaining count
        beq     $t1, $zero, p_done
        nop                             # branch delay slot

        lw      $t0, 0($sp)             # current base
        lw      $a0, 0($t0)             # item -> argument register $a0
        addiu   $t0, $t0, 4             # advance base by one word
        sw      $t0, 0($sp)
        addiu   $t1, $t1, -1            # one fewer item
        sw      $t1, 4($sp)

        jal     positive                # $v0 = max(0, item); helper may clobber $t*
        nop                             # jump delay slot

        lw      $t2, 8($sp)             # reload accumulator (helper may clobber $t*)
        addu    $t2, $t2, $v0           # add low 32 bits, wraps modulo 2^32
        sw      $t2, 8($sp)

        j       p_loop
        nop                             # jump delay slot

p_done:
        lw      $v0, 8($sp)             # low 32 result bits
        lw      $ra, 12($sp)            # restore return address
        addiu   $sp, $sp, 16            # restore 8-byte-aligned stack
        jr      $ra
        nop                             # jump delay slot