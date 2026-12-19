probe:
        subu    $sp, $sp, 24             # 8-byte-aligned frame (24 = 3*8)
        sw      $ra, 0($sp)              # caller return path
        sw      $ra, 4($sp)              # backup copy (helper may clobber $ra)
        sw      $a0, 8($sp)              # read-only word-array base
        sw      $a1, 12($sp)             # length (0..16)
        sw      $zero, 16($sp)           # running sum, low 32 bits
        li      $t0, 1
        sw      $t0, 20($sp)             # one-based index i+1, starts at 1

p_probe_loop:
        lw      $t1, 12($sp)             # length
        lw      $t2, 20($sp)             # one-based index
        sltu    $t3, $t1, $t2            # length < index ?  -> finished
        bne     $t3, $zero, p_probe_done
        nop

        lw      $t4, 8($sp)              # base
        sll     $t5, $t2, 2              # index*4
        subu    $t5, $t5, 4              # (index-1)*4 = i*4
        addu    $t4, $t4, $t5            # address of a[i]
        lw      $a0, 0($t4)              # item a[i] (signed word)
        move    $a1, $t2                 # one-based index i+1
        jal     lowmul                   # $v0 = low 32 bits of (i+1)*a[i]
        nop

        lw      $t6, 16($sp)             # reload sum (helper is caller-saved)
        addu    $t6, $t6, $v0            # accumulate modulo 2^32
        sw      $t6, 16($sp)
        lw      $t2, 20($sp)
        addiu   $t2, $t2, 1              # next one-based index
        sw      $t2, 20($sp)
        b       p_probe_loop
        nop

p_probe_done:
        lw      $v0, 16($sp)             # result: low 32 bits of the sum
        lw      $ra, 4($sp)              # restore return path
        addiu   $sp, $sp, 24             # restore 8-byte-aligned stack
        jr      $ra
        nop