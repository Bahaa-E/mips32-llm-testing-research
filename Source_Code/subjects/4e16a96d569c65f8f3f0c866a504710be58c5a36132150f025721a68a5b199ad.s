# probe: alternating digit sum of |x|, units digit taken with a + sign.
#   in : $a0 = x (32-bit word)
#   out: $v0 = low 32 bits of the alternating digit sum
#   uses only caller-saved temporaries; $sp, $s0-$s7, $fp, $gp untouched.

probe:
    move    t0, a0                     # t0 = candidate magnitude
    bgez    a0, p_have_mag             # x >= 0 : magnitude is x itself
    nop
    subu    t0, zero, a0               # x < 0 : unsigned negate (0x80000000 -> 2^31)
p_have_mag:
    li      t1, 10                     # decimal divisor
    li      v0, 0                      # running sum of digits at even positions
    li      t6, 0                      # running sum of digits at odd positions
    li      t2, 0                      # position parity: 0 = even (add), 1 = odd (subtract)

p_loop:
    beqz    t0, p_done                 # magnitude exhausted
    nop
    divu    t0, t1                     # unsigned divide by 10
    mflo    t3                         # t3 = quotient
    mfhi    t4                         # t4 = remainder = next decimal digit
    beqz    t2, p_even                 # even position -> positive term
    nop
    addu    t6, t6, t4                 # odd position -> negative term
    li      t2, 0
    j       p_next
    nop
p_even:
    addu    v0, v0, t4                 # even position -> positive term
    li      t2, 1
p_next:
    move    t0, t3                     # advance to the next digit
    j       p_loop
    nop

p_done:
    subu    v0, v0, t6                 # alternating sum = even_sum - odd_sum
    jr      ra                         # return to caller (stack still 8-byte aligned)
    nop