probe:
        addiu   $sp, $sp, -8            # 8-byte-aligned frame holding $ra
        sw      $ra, 4($sp)             # save caller return path
        move    $t0, $a0                # $t0 = cursor into array A
        move    $t1, $a1                # $t1 = cursor into array B
        move    $t2, $a2                # $t2 = elements still to inspect
        move    $v0, $zero              # running count of equal words
        beq     $t2, $zero, p_probe_ret # length 0 (or empty) -> result 0
        nop

p_probe_loop:                           # $t2 > 0 guaranteed here
        lw      $t3, 0($t0)             # word of A (signed, any bit pattern)
        lw      $t4, 0($t1)             # word of B
        addiu   $t0, $t0, 4             # advance A cursor
        addiu   $t1, $t1, 4             # advance B cursor
        addiu   $t2, $t2, -1            # one fewer element left
        bne     $t3, $t4, p_probe_next  # unequal words: skip the count
        nop
        addiu   $v0, $v0, 1             # equal words: bump the count
p_probe_next:
        bne     $t2, $zero, p_probe_loop
        nop

p_probe_ret:                            # $v0 already holds the low 32 bits
        lw      $ra, 4($sp)             # restore caller return path
        addiu   $sp, $sp, 8             # restore 8-byte-aligned stack
        jr      $ra
        nop