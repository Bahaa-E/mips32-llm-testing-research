# ============================================================================
# probe -- lexicographic signed comparison of two equal-length word arrays
#
#   IN :  $a0 = address of element 0 of array A   (read only, word aligned)
#         $a1 = address of element 0 of array B   (read only, word aligned)
#         $a2 = element count N, 0 <= N <= 16
#
#   OUT:  $v0 = -1   A < B  lexicographically (elements compared signed)
#               0   A = B
#              +1   A > B
#         (only the low 32 bits are meaningful)
#
#   Register discipline:
#       Only caller-saved registers are written: $t0, $t1, $a0-$a2, $v0.
#       $s0-$s7, $fp, $gp, $ra and $sp are never modified, so the
#       8-byte-aligned stack and the caller's return path are preserved
#       automatically (no frame is created, therefore none must be torn down).
#
#   No I/O, no syscalls, no static data, no coprocessor, no $at usage.
#   Every control transfer is followed by an explicit nop delay slot.
# ============================================================================

probe:
        beq     $a2, $zero, p_probe_ret_zero   # N == 0 : arrays equal by definition
        nop                                    # delay slot

# ----------------------------------------------------------------------------
# Main scan: compare A[i] against B[i]; first difference decides the result.
# ----------------------------------------------------------------------------
p_probe_loop:
        lw      $t0, 0($a0)                    # x = A[i]   (signed word)
        lw      $t1, 0($a1)                    # y = B[i]   (signed word)

        blt     $t0, $t1, p_probe_ret_minus    # x <  y  =>  A < B
        nop                                    # delay slot

        bgt     $t0, $t1, p_probe_ret_plus     # x >  y  =>  A > B
        nop                                    # delay slot

        # Elements are equal: advance both cursors and the remaining count.
        addiu   $a0, $a0, 4                    # next word of A
        addiu   $a1, $a1, 4                    # next word of B
        addiu   $a2, $a2, -1                   # N--
        bne     $a2, $zero, p_probe_loop       # keep scanning while N != 0
        nop                                    # delay slot

# ----------------------------------------------------------------------------
# All N compared pairs were equal.
# ----------------------------------------------------------------------------
p_probe_ret_zero:
        li      $v0, 0                         # result 0
        j       p_probe_exit
        nop                                    # delay slot

# ----------------------------------------------------------------------------
# A diverged below B at the first differing position.
# ----------------------------------------------------------------------------
p_probe_ret_minus:
        li      $v0, -1                        # result -1
        j       p_probe_exit
        nop                                    # delay slot

# ----------------------------------------------------------------------------
# A diverged above B at the first differing position.
# ----------------------------------------------------------------------------
p_probe_ret_plus:
        li      $v0, 1                         # result +1
        j       p_probe_exit
        nop                                    # delay slot

# ----------------------------------------------------------------------------
# Single return path: $ra untouched, $sp untouched, $s0-$s7/$fp/$gp untouched.
# ----------------------------------------------------------------------------
p_probe_exit:
        jr      $ra                            # hand control back to caller
        nop                                    # delay slot