# ------------------------------------------------------------------
# probe: alternating digit sum of |x|, units digit taken with + sign
#   in : $a0 = 32-bit word x
#   out: $v0 = low 32 bits of the alternating digit sum
#   uses only caller-saved temporaries ($t0-$t5); $s0-$s7, $fp, $gp,
#   $sp and $ra are untouched, so the 8-byte-aligned stack and the
#   caller return path are preserved automatically.
# ------------------------------------------------------------------
probe:
    move    $t0, $a0              # $t0 = x
    bgez    $a0, p_have_mag       # x >= 0 -> magnitude already correct
    nop
    subu    $t0, $zero, $a0       # x < 0 -> unsigned magnitude = -x
                                  # (0x80000000 maps to 2^31, handled by divu)
p_have_mag:
    li      $t2, 0                # accumulator
    li      $t3, 10               # decimal divisor
    li      $t1, 0                # parity: 0 = add, 1 = subtract
p_loop:
    beq     $t0, $zero, p_done    # all digits consumed
    nop
    divu    $t0, $t3              # unsigned split: LO = $t0/10, HI = $t0%10
    mflo    $t4                   # quotient -> next shorter number
    mfhi    $t5                   # remainder -> current digit (units first)
    beq     $t1, $zero, p_add
    nop
    sub     $t2, $t2, $t5         # tens, ten-thousands, ... : subtract
    j       p_next
    nop
p_add:
    add     $t2, $t2, $t5         # units, hundreds, ... : add
p_next:
    move    $t0, $t4              # advance one digit position
    xor     $t1, $t1, 1           # flip the sign parity
    j       p_loop
    nop
p_done:
    move    $v0, $t2              # low 32 result bits
    jr      $ra                   # back to caller
    nop