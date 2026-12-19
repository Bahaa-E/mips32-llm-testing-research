# ---------------------------------------------------------------
# probe: count indices i where A[i] == B[i]
#   $a0 = base of array A (word aligned, read only)
#   $a1 = base of array B (word aligned, read only)
#   $a2 = common length n, 0 <= n <= 16
#   returns low 32 bits of the count in $v0
#   preserves $s0-$s7, $fp, $gp, $ra, and 8-byte aligned $sp
#   uses only caller-saved temporaries $t0-$t4
# ---------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8          # 8-byte aligned frame
        sw      $ra, 0($sp)           # save caller return path

        sll     $t0, $a2, 2           # $t0 = n * 4  (byte size)
        add     $t2, $a0, $t0         # $t2 = end pointer of A
        move    $t1, $zero            # $t1 = match count = 0

        beq     $a0, $t2, p_probe_done    # n == 0 -> nothing to scan
        nop

p_probe_loop:
        lw      $t3, 0($a0)           # A[i]
        lw      $t4, 0($a1)           # B[i]
        bne     $t3, $t4, p_probe_next    # words differ -> skip count
        nop
        addiu   $t1, $t1, 1           # words equal -> count++

p_probe_next:
        addiu   $a0, $a0, 4           # advance A pointer
        addiu   $a1, $a1, 4           # advance B pointer
        bne     $a0, $t2, p_probe_loop    # more elements?
        nop

p_probe_done:
        move    $v0, $t1              # low 32 bits of the count

        lw      $ra, 0($sp)           # restore caller return path
        addiu   $sp, $sp, 8           # restore 8-byte aligned stack
        jr      $ra
        nop