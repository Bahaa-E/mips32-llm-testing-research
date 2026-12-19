probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array A,
#        $a1 = base of word array B,
#        $a2 = common length n, 0 <= n <= 16)
#   returns in $v0 the low 32 bits of the number of indices i with
#   A[i] == B[i]  (signed words, arrays are read only)
#   preserves $s0-$s7, $fp, $gp, stack alignment and return path
# ------------------------------------------------------------------
        addiu   $sp, $sp, -16             # frame: keeps $sp 8-byte aligned
        sw      $ra,  0($sp)              # save caller return path
        sw      $s0,  4($sp)              # save callee saved: match counter
        sw      $s1,  8($sp)              # save callee saved: loop index
        sw      $s2,  12($sp)             # save callee saved: element count

        move    $s0, $zero                # counter = 0
        move    $s1, $zero                # i = 0
        move    $s2, $a2                  # n
        blez    $s2, p_probe_done         # n <= 0 : nothing to compare
        nop

p_probe_loop:
        sll     $t0, $s1, 2               # byte offset = 4 * i
        add     $t1, $a0, $t0             # address of A[i]
        add     $t2, $a1, $t0             # address of B[i]
        lw      $t3, 0($t1)               # word A[i]
        lw      $t4, 0($t2)               # word B[i]
        bne     $t3, $t4, p_probe_next    # words differ -> do not count
        nop
        addiu   $s0, $s0, 1               # words equal -> counter++

p_probe_next:
        addiu   $s1, $s1, 1               # i++
        blt     $s1, $s2, p_probe_loop    # while i < n
        nop

p_probe_done:
        move    $v0, $s0                  # low 32 bits of the count

        lw      $s2, 12($sp)              # restore callee saved registers
        lw      $s1,  8($sp)
        lw      $s0,  4($sp)
        lw      $ra,  0($sp)              # restore caller return path
        addiu   $sp, $sp, 16              # restore 8-byte aligned stack
        jr      $ra                       # return to caller
        nop