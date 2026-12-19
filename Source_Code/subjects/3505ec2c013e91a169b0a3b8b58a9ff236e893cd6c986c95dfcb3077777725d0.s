# ------------------------------------------------------------------
# probe: count the indices at which two equal-length word arrays hold
#        identical words.
#
#   in :  $a0 = base address of array A (read-only, word aligned)
#         $a1 = base address of array B (read-only, word aligned)
#         $a2 = common element count (0 .. 16)
#   out:  $v0 = low 32 bits of the number of matching indices
#   side effects: none (memory untouched, $s0-$s7/$fp/$gp/$sp saved)
#
#   registers used (all caller-saved except $s0, which is saved):
#     $s0 = running match count
#     $t0 = walking pointer into A
#     $t1 = walking pointer into B
#     $t2 = remaining element count
#     $t3 = word loaded from A
#     $t4 = word loaded from B
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16         # 16-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 12($sp)          # save caller return path
        sw      $s0, 8($sp)           # save callee-saved $s0

        move    $s0, $zero            # count := 0
        beq     $a2, $zero, p_probe_ret   # length 0 -> nothing to compare
        nop

        move    $t0, $a0              # pA := base of A
        move    $t1, $a1              # pB := base of B
        move    $t2, $a2              # n  := length

p_probe_loop:
        lw      $t3, 0($t0)           # word of A at current index
        lw      $t4, 0($t1)           # word of B at same index
        bne     $t3, $t4, p_probe_next    # unequal -> do not count
        nop
        addiu   $s0, $s0, 1           # equal -> bump counter

p_probe_next:
        addiu   $t0, $t0, 4           # advance A pointer (word = 4 bytes)
        addiu   $t1, $t1, 4           # advance B pointer
        addiu   $t2, $t2, -1          # one fewer element left
        bne     $t2, $zero, p_probe_loop
        nop

p_probe_ret:
        move    $v0, $s0              # result (count <= 16, fits in 32 bits)

        lw      $s0, 8($sp)           # restore callee-saved $s0
        lw      $ra, 12($sp)          # restore return address
        addiu   $sp, $sp, 16          # pop frame, $sp back to 8-byte alignment
        jr      $ra                   # return to caller
        nop