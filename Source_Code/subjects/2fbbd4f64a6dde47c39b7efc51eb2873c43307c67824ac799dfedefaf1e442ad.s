probe:
        # ---- prologue: 24-byte frame keeps $sp 8-byte aligned ----
        addiu   $sp, $sp, -24
        sw      $ra, 20($sp)
        sw      $s0,  0($sp)
        sw      $s1,  4($sp)
        sw      $s2,  8($sp)
        sw      $s3, 12($sp)

        move    $s0, $a0               # $s0 = pointer into array A
        move    $s1, $a1               # $s1 = pointer into array B
        move    $s2, $a2               # $s2 = remaining element count
        move    $s3, $zero             # $s3 = match counter

p_probe_loop:
        beq     $s2, $zero, p_probe_done
        nop                            # delay-slot nop

        lw      $t0, 0($s0)            # word from A
        lw      $t1, 0($s1)            # word from B

        bne     $t0, $t1, p_probe_next
        nop                            # delay-slot nop

        addiu   $s3, $s3, 1            # words equal: count it

p_probe_next:
        addiu   $s0, $s0, 4            # advance A
        addiu   $s1, $s1, 4            # advance B
        addiu   $s2, $s2, -1           # one fewer element
        b       p_probe_loop
        nop                            # delay-slot nop

p_probe_done:
        move    $v0, $s3               # low 32 bits of the count

        # ---- epilogue: restore saved registers and $sp ----
        lw      $s0,  0($sp)
        lw      $s1,  4($sp)
        lw      $s2,  8($sp)
        lw      $s3, 12($sp)
        lw      $ra, 20($sp)
        addiu   $sp, $sp, 24
        jr      $ra
        nop                            # delay-slot nop