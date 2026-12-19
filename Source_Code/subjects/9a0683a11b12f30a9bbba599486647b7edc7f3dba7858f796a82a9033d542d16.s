# ------------------------------------------------------------------
# probe: count the indices i (0 <= i < $a2) for which
#            word[i] of array A ($a0) == word[i] of array B ($a1)
#
#   in :  $a0 = base of array A (read-only, word aligned)
#         $a1 = base of array B (read-only, word aligned)
#         $a2 = common element count (0 .. 16)
#   out:  $v0 = low 32 bits of the number of matching indices
#   side effects: none (only caller-saved registers used,
#                 $s0-$s7, $fp, $gp untouched, $sp restored)
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8          # 8-byte aligned frame for $ra
        sw      $ra, 0($sp)           # save caller return path

        move    $t0, $a0              # $t0 = cursor into A
        move    $t1, $a1              # $t1 = cursor into B
        move    $t2, $a2              # $t2 = remaining element count
        li      $v0, 0                # running match count

        beqz    $t2, p_probe_done     # length 0 -> result 0
        nop

p_probe_loop:
        lw      $t3, 0($t0)           # A[i]
        lw      $t4, 0($t1)           # B[i]
        addiu   $t0, $t0, 4           # advance A
        addiu   $t1, $t1, 4           # advance B
        addiu   $t2, $t2, -1          # one fewer element

        beq     $t3, $t4, p_probe_eq  # words equal?
        nop

p_probe_next:
        bnez    $t2, p_probe_loop     # more elements left?
        nop

p_probe_done:
        lw      $ra, 0($sp)           # restore return address
        addiu   $sp, $sp, 8           # restore 8-byte aligned stack
        jr      $ra                   # back to caller
        nop

p_probe_eq:
        addiu   $v0, $v0, 1           # count this matching index
        b       p_probe_next          # continue scanning
        nop