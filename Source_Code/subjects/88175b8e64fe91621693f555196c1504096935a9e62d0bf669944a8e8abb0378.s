probe:
# ------------------------------------------------------------------
# probe - trailing zero-bit count (ctz)
#
#   in   : $a0 = 32-bit argument word
#   out  : $v0 = number of least-significant zero bits of $a0
#                ($v0 = 32 when the argument is zero)
#
#   clobbers : $v0, $v1, $t0, $a0   (all caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra
#   stack    : untouched, so the 8-byte-aligned $sp is already intact
#   return   : normal $ra jump-link path
# ------------------------------------------------------------------

    li      $v0, 32                 # default answer: argument is zero
    move    $v1, $zero              # running count of trailing zeros
    beq     $a0, $zero, p_probe_ret # zero word -> 32
    nop

p_probe_loop:
    and     $t0, $a0, 1             # isolate the candidate bit 0
    bne     $t0, $zero, p_probe_hit # set bit found -> count is final
    nop
    srli    $a0, $a0, 1             # shift to the next candidate bit
    addi    $v1, $v1, 1             # record one more trailing zero
    bne     $a0, $zero, p_probe_loop
    nop
    # Defensive fall-through: unreachable for a non-zero argument,
    # $v0 already holds 32.
    j       p_probe_ret
    nop

p_probe_hit:
    move    $v0, $v1                # return the trailing zero count

p_probe_ret:
    jr      $ra                     # back to the caller
    nop