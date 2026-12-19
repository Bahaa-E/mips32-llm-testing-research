# ---------------------------------------------------------------------------
# probe: count the indices at which two equal-length word arrays hold equal
#        words.
#   in :  $a0 = base of array A (read-only)
#         $a1 = base of array B (read-only)
#         $a2 = common length (0 .. 16)
#   out:  $v0 = low 32 bits of the number of matching indices
#   side effects: none ($s0-$s7, $fp, $gp preserved, stack 8-byte aligned,
#                  $ra returned untouched, no I/O, no syscalls)
# ---------------------------------------------------------------------------
probe:
        # ---- prologue: 16-byte frame keeps $sp on an 8-byte boundary -------
        addiu   $sp, $sp, -16
        sw      $s0,  0($sp)
        sw      $s1,  4($sp)
        sw      $s2,  8($sp)
        sw      $s3, 12($sp)

        move    $s0, $a0                 # cursor into array A
        move    $s1, $a1                 # cursor into array B
        move    $s3, $a2                 # indices still to examine
        move    $s2, $zero               # running match counter

p_probe_loop:
        beq     $s3, $zero, p_probe_done # length 0 (or exhausted) -> finish
        nop                              # explicit delay-slot filler

        lw      $t0,   0($s0)            # word of A
        lw      $t1,   0($s1)            # word of B
        addiu   $s0, $s0, 4              # advance A by one word
        addiu   $s1, $s1, 4              # advance B by one word
        addiu   $s3, $s3, -1             # one index fewer to test

        bne     $t0, $t1, p_probe_loop   # words differ -> next index
        nop                              # explicit delay-slot filler

        addiu   $s2, $s2, 1              # words equal -> tally this index
        j       p_probe_loop             # examine the next index
        nop                              # explicit delay-slot filler

p_probe_done:
        move    $v0, $s2                 # result: low 32 bits of the count

        # ---- epilogue: restore saved state and the caller return path ------
        lw      $s0,  0($sp)
        lw      $s1,  4($sp)
        lw      $s2,  8($sp)
        lw      $s3, 12($sp)
        addiu   $sp, $sp, 16             # 8-byte-aligned stack restored
        jr      $ra                      # return to caller
        nop                              # explicit delay-slot filler