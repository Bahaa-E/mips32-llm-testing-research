# ------------------------------------------------------------------
# probe: count the indices i (0 <= i < n) for which A[i] == B[i]
#
#   in :  $a0 = base address of word array A   (read only)
#         $a1 = base address of word array B   (read only)
#         $a2 = common element count n, 0 <= n <= 16
#   out:  $v0 = low 32 bits of the number of matching indices
#   side effects: none on memory; $s0-$s7, $fp, $gp, $ra and the
#                 8-byte-aligned stack pointer are preserved.
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16          # 16-byte frame keeps $sp 8-byte aligned
        sw      $ra, 12($sp)           # save return path
        sw      $s0, 8($sp)            # save callee-saved registers
        sw      $s1, 4($sp)
        sw      $s2, 0($sp)

        move    $s0, $a0               # $s0 = cursor into A
        move    $s1, $a1               # $s1 = cursor into B
        move    $s2, $zero             # $s2 = match counter (0)

        beq     $a2, $zero, p_probe_done   # n == 0 -> result is 0
        nop                                # branch delay slot

p_probe_loop:
        lw      $t0, 0($s0)                # A[i]
        lw      $t1, 0($s1)                # B[i]
        addiu   $s0, $s0, 4                # advance both cursors
        addiu   $s1, $s1, 4
        bne     $t0, $t1, p_probe_next     # words differ -> skip the count
        nop                                # branch delay slot

        addiu   $s2, $s2, 1                # words equal -> count it
p_probe_next:
        addiu   $a2, $a2, -1               # one index consumed
        bne     $a2, $zero, p_probe_loop   # more indices left?
        nop                                # branch delay slot

p_probe_done:
        move    $v0, $s2                   # low 32 bits of the count

        lw      $s2, 0($sp)                # restore callee-saved registers
        lw      $s1, 4($sp)
        lw      $s0, 8($sp)
        lw      $ra, 12($sp)               # restore caller return path
        addiu   $sp, $sp, 16               # stack back to 8-byte alignment
        jr      $ra                        # return
        nop                                # branch delay slot