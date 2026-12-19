probe:
        addiu   $sp, $sp, -16          # 8-byte aligned frame
        sw      $ra,  12($sp)          # caller return path
        sw      $s0,   8($sp)          # preserved register
        sw      $s1,   4($sp)          # preserved register

        bltz    $a0, p_negate          # x < 0 ?
        nop                            # explicit delay-slot nop

        move    $s0, $a0               # magnitude = x
        j       p_count
        nop                            # explicit delay-slot nop

p_negate:
        subu    $s0, $zero, $a0        # magnitude = -x (unsigned wrap for 0x80000000)

p_count:
        li      $s1, 1                 # zero counts as one digit
        li      $t0, 10                # decimal radix

p_loop:
        sltu    $t1, $s0, $t0          # magnitude < 10 ?
        bne     $t1, $zero, p_done
        nop                            # explicit delay-slot nop

        divu    $s0, $t0               # unsigned magnitude / 10
        mflo    $s0
        addiu   $s1, $s1, 1            # one more decimal digit
        j       p_loop
        nop                            # explicit delay-slot nop

p_done:
        move    $v0, $s1               # low 32 result bits

        lw      $s1,   4($sp)          # restore preserved register
        lw      $s0,   8($sp)          # restore preserved register
        lw      $ra,  12($sp)          # restore caller return path
        addiu   $sp, $sp, 16           # restore 8-byte-aligned stack
        jr      $ra
        nop                            # explicit delay-slot nop