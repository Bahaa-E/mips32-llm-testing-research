# ---------------------------------------------------------------------------
# probe: lexicographic signed comparison of two equal-length word arrays
#
#   $a0 = base address of array A (read-only, word aligned)
#   $a1 = base address of array B (read-only, word aligned)
#   $a2 = common element count (0 .. 16)
#
#   returns in $v0 (low 32 bits):
#        -1  if A < B  at the first differing index (signed)
#         0  if A and B are element-wise equal
#         1  if A > B  at the first differing index (signed)
#
# Register discipline:
#   * Only caller-saved temporaries ($t0-$t5) and $v0 are used.
#   * $s0-$s7, $fp, $gp, $ra and $sp are never written, so no save/restore
#     prologue or epilogue is required and the incoming 8-byte stack
#     alignment is handed back untouched.
#   * No stack frame is created, therefore the caller return path
#     (jr $ra + delay-slot nop) is the whole epilogue.
# ---------------------------------------------------------------------------
probe:
        li      $v0, 0                      # assume "equal" until proven

        beq     $a2, $zero, p_ret           # length 0 -> arrays are equal
        nop                                 # delay-slot nop

        move    $t0, $a0                    # $t0 = &A[i]
        move    $t1, $a1                    # $t1 = &B[i]
        move    $t2, $a2                    # $t2 = remaining element count

p_loop:                                     # invariant: $t2 > 0
        lw      $t3, 0($t0)                 # $t3 = A[i]   (signed word)
        lw      $t4, 0($t1)                 # $t4 = B[i]   (signed word)

        slt     $t5, $t3, $t4               # $t5 = (A[i] < B[i]) unsigned-safe
        beq     $t5, $zero, p_ge            # not strictly less -> test greater
        nop

        li      $v0, -1                     # A precedes B lexicographically
        j       p_ret                       # first difference decides
        nop

p_ge:
        sgt     $t5, $t3, $t4               # $t5 = (A[i] > B[i])
        beq     $t5, $zero, p_next          # elements equal -> keep scanning
        nop

        li      $v0, 1                      # A follows B lexicographically
        j       p_ret                       # first difference decides
        nop

p_next:                                     # A[i] == B[i], advance both
        addi    $t0, $t0, 4                 # next word of A
        addi    $t1, $t1, 4                 # next word of B
        addi    $t2, $t2, -1                # one fewer element
        bne     $t2, $zero, p_loop          # loop while elements remain
        nop

p_ret:                                      # $v0 already holds -1, 0 or 1
        jr      $ra                         # return to caller
        nop                                 # delay-slot nop