probe:
        # ---- prologue: 16-byte (8-byte aligned) frame ----
        addiu   $sp, $sp, -16
        sw      $ra,  12($sp)       # keep caller return path
        sw      $s0,   8($sp)       # preserve callee-saved
        sw      $s1,   4($sp)
        sw      $s3,   0($sp)

        # ---- set up loop state in callee-saved regs ----
        move    $s0, $a0            # $s0 = current element pointer
        sll     $t0, $a1, 2         # 4 * length
        addu    $s1, $s0, $t0       # $s1 = end pointer (base + 4*len)
        move    $s3, $zero          # $s3 = running sum (mod 2^32)

p_loop:
        beq     $s0, $s1, p_done    # all items processed?
        nop                         # explicit delay-slot nop

        lw      $t0, 0($s0)         # load signed item
        move    $a0, $t0            # argument: item
        jal     positive            # $v0 = max(0, item)
        nop                         # explicit delay-slot nop

        addu    $s3, $s3, $v0       # accumulate low 32 bits (wraps mod 2^32)
        addiu   $s0, $s0, 4         # next word
        j       p_loop
        nop                         # explicit delay-slot nop

p_done:
        move    $v0, $s3            # return low 32 result bits

        # ---- epilogue: restore state and stack ----
        lw      $s3,   0($sp)
        lw      $s1,   4($sp)
        lw      $s0,   8($sp)
        lw      $ra,  12($sp)
        addiu   $sp, $sp, 16        # 8-byte aligned again
        jr      $ra
        nop                         # explicit delay-slot nop