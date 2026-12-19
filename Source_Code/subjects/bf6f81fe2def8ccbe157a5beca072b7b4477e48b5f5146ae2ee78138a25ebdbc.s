# ---------------------------------------------------------------------------
# probe: alternating digit sum of |x|, sign pattern +,-,+,-,... starting
#        with the units digit.
#   in :  $a0 = x  (32-bit word)
#   out:  $v0 = low 32 bits of the alternating digit sum
#   clobbers caller-saved $t0-$t5 only; $s0-$s7, $fp, $gp, $sp untouched.
#   No stack frame is opened, so the 8-byte-aligned stack and the caller
#   return path are restored by construction.
# ---------------------------------------------------------------------------
probe:
    li    $t1, 10              # decimal base
    li    $t2, 0               # running alternating sum
    li    $t3, 0               # sign toggle: 0 = add, 1 = subtract

    bltz  $a0, p_probe_neg     # negative input needs negating
    nop                        # branch delay slot

p_probe_pos:
    move  $t0, $a0             # magnitude already non-negative
    j     p_probe_loop
    nop                        # jump delay slot

p_probe_neg:
    subu  $t0, $zero, $a0      # two's-complement negate (0x80000000 safe)

# --- digit walk: peel one decimal digit per pass, least significant first ---
p_probe_loop:
    divu  $t0, $t1             # unsigned split: magnitude / 10
    mflo  $t4                  # quotient  -> shorter magnitude
    mfhi  $t5                  # remainder -> current decimal digit

    beqz  $t3, p_probe_add     # even position (units, hundreds, ...)
    nop                        # branch delay slot

    subu  $t2, $t2, $t5        # odd position: subtract the digit
    j     p_probe_next
    nop                        # jump delay slot

p_probe_add:
    addu  $t2, $t2, $t5        # even position: add the digit

p_probe_next:
    xori  $t3, $t3, 1          # flip the sign for the next digit
    move  $t0, $t4             # advance to the next digit
    bnez  $t0, p_probe_loop    # more digits remain?
    nop                        # branch delay slot

    move  $v0, $t2             # low 32 result bits
    jr    $ra                  # back to the caller
    nop                        # jump delay slot