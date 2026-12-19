probe:
# ------------------------------------------------------------------
# probe(x) : alternating digit sum of |x|
#
#   $a0 = x          (32-bit word, the only scalar argument)
#   $v0 = result     (low 32 bits)
#
#   The units digit enters with a '+' sign, the tens digit with a
#   '-', the hundreds with '+', and so on, alternating outward.
#   |x| is treated as an unsigned magnitude so that 0x80000000
#   (2147483648) is digitised correctly as well.
#
#   Only caller-saved temporaries ($t0-$t5) are touched, therefore
#   $s0-$s7, $fp, $gp, the 8-byte-aligned stack and the return path
#   through $ra are all left exactly as they were found.
# ------------------------------------------------------------------

    move   $t0, $a0              # working copy of the magnitude
    bgez   $t0, p_have_abs       # already non-negative as a signed word?
    nop
    neg    $t0, $t0              # two's-complement negate; for 0x80000000
                                 # the bits are unchanged, which is the
                                 # correct unsigned magnitude 2^31
p_have_abs:
    li     $t1, 1                # running sign: +1 starts at the units digit
    li     $t2, 0                # running alternating sum
    li     $t3, 10               # decimal base

p_next_digit:
    beq    $t0, $zero, p_done    # nothing left (also covers x == 0)
    nop
    divu   $t0, $t3              # unsigned divide: $t0 / 10
    mfhi   $t4                   # remainder = least significant digit
    mflo   $t0                   # quotient  = digits still to process
    mult   $t4, $t1              # digit * (+1 or -1)
    mflo   $t4
    addu   $t2, $t2, $t4         # accumulate the signed digit
    subu   $t1, $zero, $t1       # flip the sign for the next digit out
    j      p_next_digit
    nop

p_done:
    move   $v0, $t2              # low 32 result bits
    jr     $ra                   # hand control back to the caller
    nop