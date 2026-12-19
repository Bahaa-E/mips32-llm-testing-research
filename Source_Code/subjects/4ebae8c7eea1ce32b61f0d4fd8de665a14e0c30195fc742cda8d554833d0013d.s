probe:
# ------------------------------------------------------------------
# probe -- trailing zero-bit count (popcount of ~x & -x position)
#
#   in :  $a0 = 32-bit argument word
#   out:  $v0 = number of least-significant zero bits of $a0
#               ($v0 == 32 when $a0 == 0)
#
#   Clobbers only caller-saved temporaries $t0-$t2 (and the result
#   register $v0).  $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned
#   stack are never touched, so no save/restore is required and the
#   caller's return path is left intact.
# ------------------------------------------------------------------

        move    $t0, $a0             # t0 = argument word
        li      $v0, 32              # default answer: every bit is zero
        beq     $t0, $zero, p_ret    # word == 0  ->  result is 32
        nop                          # branch delay slot

        li      $v0, 0               # running count of trailing zeros
        li      $t1, 1               # single-bit mask, starts at bit 0

p_scan:
        and     $t2, $t0, $t1        # isolate the bit currently tested
        bne     $t2, $zero, p_done   # first 1-bit found -> stop scanning
        nop                          # branch delay slot

        sll     $t1, $t1, 1          # move mask one bit higher
        addi    $v0, $v0, 1          # that bit was a trailing zero
        j       p_scan               # keep scanning
        nop                          # jump delay slot

p_done:
        # $v0 already holds the trailing zero count (0..31 here)

p_ret:
        jr      $ra                  # hand control back to the caller
        nop                          # jump delay slot