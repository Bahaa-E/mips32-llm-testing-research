probe:
# ------------------------------------------------------------------
# probe : lexicographic signed comparison of two equal-length
#         32-bit word arrays.
#   in  : $a0 = base address of array A (read only)
#         $a1 = base address of array B (read only)
#         $a2 = element count, 0 .. 16
#   out : $v0 = -1  if A < B
#                0  if A == B
#               +1  if A > B      (low 32 result bits)
#   clobbers only caller-saved $t0-$t5; $s0-$s7, $fp, $gp and $sp
#   are never written, so the 8-byte-aligned stack and the caller
#   return path are left exactly as found.
# ------------------------------------------------------------------

        beq     $a2, $zero, p_equal          # n == 0 : arrays are equal
        nop

        move    $t0, $a0                     # $t0 = &A[i]
        move    $t1, $a1                     # $t1 = &B[i]
        move    $t2, $a2                     # $t2 = elements still to check

p_loop:
        lw      $t3, 0($t0)                  # $t3 = A[i]  (signed word)
        lw      $t4, 0($t1)                  # $t4 = B[i]  (signed word)

        slt     $t5, $t3, $t4                # $t5 = (A[i] < B[i])
        beq     $t5, $zero, p_test_greater   # not less : test greater
        nop

        addiu   $v0, $zero, -1               # first difference decides: A < B
        jr      $ra                          # return -1 (0xFFFFFFFF)
        nop

p_test_greater:
        slt     $t5, $t4, $t3                # $t5 = (B[i] < A[i])
        beq     $t5, $zero, p_advance        # equal here : keep scanning
        nop

        addiu   $v0, $zero, 1                # first difference decides: A > B
        jr      $ra                          # return +1
        nop

p_advance:
        addiu   $t0, $t0, 4                  # next A element
        addiu   $t1, $t1, 4                  # next B element
        addiu   $t2, $t2, -1                 # one fewer element
        bne     $t2, $zero, p_loop           # more elements : continue
        nop

p_equal:
        move    $v0, $zero                   # every pair equal (or n == 0)
        jr      $ra                          # return 0
        nop