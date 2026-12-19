probe:
# ------------------------------------------------------------------
# probe : lexicographic signed comparison of two equal-length
#         32-bit signed word arrays.
#
#   in   $a0 = base address of array A (read only)
#   in   $a1 = base address of array B (read only)
#   in   $a2 = common element count, 0 .. 16
#
#   out  $v0 = -1 (0xFFFFFFFF) when A < B
#          0 (0x00000000) when A == B
#          1 (0x00000001) when A > B
#
# Only caller-saved temporaries ($t0-$t5) and $v0 are used, so
# $s0-$s7, $fp, $gp, $ra and $sp are never modified: the 8-byte
# aligned stack and the caller return path are left intact.
# ------------------------------------------------------------------
        beq     $a2, $zero, p_probe_equal       # n == 0 -> arrays equal
        nop                                     # branch delay slot

        move    $t0, $a0                         # $t0 = cursor into A
        move    $t1, $a1                         # $t1 = cursor into B
        move    $t2, $a2                         # $t2 = elements remaining

p_probe_loop:
        lw      $t3, 0($t0)                      # $t3 = a[i]
        lw      $t4, 0($t1)                      # $t4 = b[i]

        slt     $t5, $t3, $t4                    # signed: a[i] < b[i] ?
        bne     $t5, $zero, p_probe_less         # first difference decides
        nop                                     # branch delay slot

        slt     $t5, $t4, $t3                    # signed: b[i] < a[i] ?
        bne     $t5, $zero, p_probe_greater      # first difference decides
        nop                                     # branch delay slot

        addiu   $t0, $t0, 4                      # advance A cursor
        addiu   $t1, $t1, 4                      # advance B cursor
        addiu   $t2, $t2, -1                     # one fewer element
        bne     $t2, $zero, p_probe_loop         # prefix still tied
        nop                                     # branch delay slot

p_probe_equal:                                   # all elements equal
        li      $v0, 0                           # result 0
        jr      $ra                              # return to caller
        nop                                     # jump delay slot

p_probe_less:                                    # A < B
        li      $v0, -1                          # result 0xFFFFFFFF
        jr      $ra                              # return to caller
        nop                                     # jump delay slot

p_probe_greater:                                 # A > B
        li      $v0, 1                           # result 1
        jr      $ra                              # return to caller
        nop                                     # jump delay slot