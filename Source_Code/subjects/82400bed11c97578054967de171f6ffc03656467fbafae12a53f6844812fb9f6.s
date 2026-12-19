probe:
        # ------------------------------------------------------------------
        # probe - sum of magnitudes of a read-only word array, mod 2^32
        #
        #   in :  $a0 = base address of the word array (read-only)
        #         $a1 = element count (0 .. 16)
        #   out:  $v0 = low 32 bits of the sum of the magnitudes
        #
        #   Each element is handed to the supplied routine `magnitude`
        #   (argument in $a0, unsigned result in $v0) exactly once.
        #   `magnitude` may destroy every caller-saved register
        #   ($a0-$a3, $t0-$t9, $v0-$v1, $ra), so all loop state is kept
        #   in this frame rather than in temporaries.
        #
        #   $s0-$s7, $fp and $gp are never written, hence preserved.
        #   $sp is 8-byte aligned on entry and on exit.
        # ------------------------------------------------------------------
        addiu   $sp, $sp, -24         # 24-byte frame keeps $sp 8-byte aligned
        sw      $ra,   0($sp)         # save caller return path
        sw      $a0,   4($sp)         # slot  4 : array base
        sw      $a1,   8($sp)         # slot  8 : element count
        sw      $zero, 12($sp)        # slot 12 : loop index  = 0
        sw      $zero, 16($sp)        # slot 16 : running sum = 0
        nop

p_probe_loop:
        lw      $t0,  12($sp)         # index
        lw      $t1,   8($sp)         # count
        slt     $t2, $t0, $t1         # index < count ?
        beq     $t2, $zero, p_probe_done
        nop                           # branch delay slot

        sll     $t2, $t0, 2           # byte offset = index * 4
        lw      $t3,   4($sp)         # base
        addu    $t3, $t3, $t2
        lw      $a0,   0($t3)         # signed element -> argument $a0

        jal     magnitude             # $v0 = unsigned magnitude of element
        nop                           # jump delay slot

        lw      $t3,  16($sp)         # running sum
        addu    $t3, $t3, $v0         # accumulate, wraps naturally mod 2^32
        sw      $t3,  16($sp)
        lw      $t3,  12($sp)
        addiu   $t3, $t3, 1           # ++index
        sw      $t3,  12($sp)
        j       p_probe_loop
        nop                           # jump delay slot

p_probe_done:
        lw      $v0,  16($sp)         # low 32 bits of the total
        lw      $ra,   0($sp)         # restore caller return path
        addiu   $sp, $sp, 24          # restore 8-byte-aligned stack
        jr      $ra
        nop                           # jump delay slot