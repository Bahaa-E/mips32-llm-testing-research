probe:
# ------------------------------------------------------------------
# probe -- lexicographic signed comparison of two equal-length
#          arrays of 32-bit signed words.
#
#   $a0 = base address of array A (read-only)
#   $a1 = base address of array B (read-only)
#   $a2 = common element count, 0..16
#
#   $v0 = -1  (0xFFFFFFFF) if A < B
#   $v0 =  0  (0x00000000) if A == B
#   $v0 = +1  (0x00000001) if A > B
#
# Register discipline:
#   Only caller-saved $t0-$t5 and $v0 are written.  $s0-$s7, $fp,
#   $gp, $sp and $ra are never touched, so the 8-byte-aligned stack
#   and the caller return path are automatically preserved.  No
#   helper is called, hence no stack frame is required at all.
#
# Every branch and jump is followed by an explicit nop, so the code
# behaves identically whether or not the assembler/MIPS model
# simulates branch delay slots.
# ------------------------------------------------------------------

        li      $v0, 0                      # default verdict: equal
        beqz    $a2, p_ret                  # n == 0 -> arrays equal
        nop

        move    $t0, $a0                    # p -> current A element
        move    $t1, $a1                    # q -> current B element
        move    $t2, $a2                    # elements still to scan

p_loop:
        lw      $t3, 0($t0)                 # A[i]
        lw      $t4, 0($t1)                 # B[i]

        slt     $t5, $t3, $t4               # A[i] < B[i] ?
        bnez    $t5, p_less                 #   yes -> A precedes B
        nop

        slt     $t5, $t4, $t3               # B[i] < A[i] ?
        bnez    $t5, p_greater              #   yes -> A follows B
        nop

        addi    $t0, $t0, 4                 # advance A pointer
        addi    $t1, $t1, 4                 # advance B pointer
        addi    $t2, $t2, -1                # one fewer element
        bnez    $t2, p_loop                 # elements tie: keep going
        nop

        j       p_ret                       # all pairs equal
        nop

p_less:
        li      $v0, -1                     # 0xFFFFFFFF : A < B
        j       p_ret
        nop

p_greater:
        li      $v0, 1                      # 0x00000001 : A > B

p_ret:
        jr      $ra                         # return to caller
        nop