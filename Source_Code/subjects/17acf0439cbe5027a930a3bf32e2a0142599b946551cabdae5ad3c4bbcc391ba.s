# ------------------------------------------------------------------
# probe: count the indices at which two equal-length word arrays hold
#        identical words.
#
#   in :  $a0 = base of array A (read-only, word aligned)
#         $a1 = base of array B (read-only, word aligned)
#         $a2 = common element count (0 .. 16)
#   out:  $v0 = low 32 bits of the number of matching indices
#
#   clobbers only caller-saved $t0-$t4 and $v0.
#   $s0-$s7, $fp, $gp untouched; no stack frame is created, so the
#   8-byte stack alignment and the return path are left as found.
# ------------------------------------------------------------------
probe:
        li      $v0, 0                  # running match count = 0
        li      $t0, 0                  # index i = 0
        move    $t1, $a0                # p -> A[i]
        move    $t2, $a1                # q -> B[i]
        beq     $a2, $zero, p_probe_ret # length 0: nothing to compare
        nop                             # explicit delay-slot filler

p_probe_loop:
        lw      $t3, 0($t1)             # A[i]
        lw      $t4, 0($t2)             # B[i]
        addiu   $t1, $t1, 4             # advance A pointer
        addiu   $t2, $t2, 4             # advance B pointer
        bne     $t3, $t4, p_probe_next  # words differ: skip the count
        nop                             # explicit delay-slot filler
        addiu   $v0, $v0, 1             # words equal: count++

p_probe_next:
        addiu   $t0, $t0, 1             # i++
        bne     $t0, $a2, p_probe_loop  # more elements?
        nop                             # explicit delay-slot filler

p_probe_ret:
        jr      $ra                     # caller-saved regs only: return
        nop                             # explicit delay-slot filler