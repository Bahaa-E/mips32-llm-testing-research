# ------------------------------------------------------------------
# probe : alternating digit sum of |x|, sign starts '+' at the units
#         digit and flips on every more significant digit.
#   in  : $a0 = x (32-bit word)
#   out : $v0 = low 32 bits of the result
#   clobbers caller-saved $t0-$t5 only; $s0-$s7, $fp, $gp untouched.
#   $sp stays 8-byte aligned, $ra is saved and restored.
# ------------------------------------------------------------------
probe:
    addiu   $sp, $sp, -8           # 8-byte frame -> alignment preserved
    sw      $ra, 4($sp)            # keep the caller return path

    # ---------- |x| (unsigned word semantics, INT_MIN safe) ----------
    bltz    $a0, p_negate          # x < 0 ?
    nop
    move    $t0, $a0               # $t0 = x
    j       p_abs_done
    nop
p_negate:
    subu    $t0, $zero, $a0        # $t0 = -x  == |x| as a 32-bit word

p_abs_done:
    li      $t1, 1                 # sign flag: 1 = add, 0 = subtract
    li      $t2, 0                 # running alternating sum
    li      $t3, 10                # decimal radix

    # ---------- walk the decimal digits, least significant first -----
p_digit_loop:
    beq     $t0, $zero, p_done     # no digits left
    nop
    divu    $t0, $t3               # unsigned divide by 10
    mfhi    $t4                    # $t4 = remainder = next digit
    mflo    $t0                    # $t0 = quotient
    subu    $t5, $zero, $t4        # $t5 = -digit
    beq     $t1, $zero, p_apply
    nop
    move    $t5, $t4               # $t5 = +digit
p_apply:
    addu    $t2, $t2, $t5          # accumulate with the current sign
    xori    $t1, $t1, 1            # flip the sign for the next digit
    j       p_digit_loop
    nop

p_done:
    move    $v0, $t2               # low 32 result bits
    lw      $ra, 4($sp)            # restore return path
    addiu   $sp, $sp, 8            # restore 8-byte-aligned stack
    jr      $ra
    nop