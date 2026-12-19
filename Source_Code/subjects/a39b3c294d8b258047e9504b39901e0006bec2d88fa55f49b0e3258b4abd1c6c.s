probe:
# ------------------------------------------------------------------
# probe($a0) : alternating digit sum of |$a0|
#
#   The absolute value of the 32-bit word is taken, then its decimal
#   digits are consumed from the least significant end.  The units
#   digit enters with a '+' sign, the tens digit with a '-' sign, the
#   hundreds with '+', and so on.  The low 32 result bits are left in
#   $v0.
#
#   Clobbers only caller-saved temporaries ($t0-$t7, $a0, $v1).
#   $s0-$s7 and $gp are never written; $fp is saved and restored;
#   $sp is moved by exactly 8 bytes so its 8-byte alignment survives.
# ------------------------------------------------------------------

    addiu   $sp, $sp, -8            # 8-byte frame: keeps $sp 8-byte aligned
    sw      $ra, 4($sp)             # save caller return path
    sw      $fp, 0($sp)             # save frame pointer

# ---- |x| : clear the sign bit, then add it back if it was set ----
    move    $t0, $a0                # $t0 = x
    sra     $t1, $t0, 31            # $t1 = 0 when x >= 0, -1 when x < 0
    xor     $t0, $t0, $t1           # flip the sign bit only when negative
    subu    $t0, $t0, $t1           # $t0 = |x| (unsigned view, safe for 0x80000000)

# ---- walk the decimal digits, least significant first ----
    li      $v0, 0                  # running alternating sum
    li      $t3, 10                 # decimal base
    li      $t5, 0                  # 0 = '+' phase, 1 = '-' phase

p_probe_loop:
    beq     $t0, $zero, p_probe_done
    nop                             # branch delay slot

    divu    $t0, $t3                # unsigned split: also correct for 0x80000000
    mflo    $t1                     # $t1 = quotient  (next digit position)
    mfhi    $t4                     # $t4 = remainder (current digit)

    negu    $t6, $t5                # $t6 = 0 on '+' phases, -1 on '-' phases
    xor     $t7, $t4, $t6
    subu    $t7, $t7, $t6           # $t7 = digit, negated on '-' phases

    addu    $v0, $v0, $t7           # accumulate (wraps naturally to low 32 bits)

    xori    $t5, $t5, 1             # flip the sign phase for the next digit
    move    $t0, $t1                # advance to the next digit position

    j       p_probe_loop
    nop                             # jump delay slot

p_probe_done:
    lw      $fp, 0($sp)             # restore frame pointer
    lw      $ra, 4($sp)             # restore caller return path
    addiu   $sp, $sp, 8             # pop frame, $sp 8-byte aligned again
    jr      $ra
    nop                             # return delay slot