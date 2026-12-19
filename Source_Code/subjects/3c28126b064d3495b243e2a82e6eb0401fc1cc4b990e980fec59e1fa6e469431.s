probe:
# ---------------------------------------------------------------------------
# probe(a0) -> v0 = number of decimal digits of |a0|   (|0| counts as 1 digit)
#
# a0 : 32-bit signed word, magnitude taken as an unsigned word so that
#      a0 = 0x80000000 yields 2147483648 -> 10 digits.
#
# Only caller-saved temporaries ($t0-$t7) are written.  $s0-$s7, $fp, $gp,
# $sp and $ra are never touched, so the 8-byte-aligned stack and the caller
# return path are left exactly as found (no stack frame is required).
# ---------------------------------------------------------------------------

    sra   $t0, $a0, 31          # t0 = 0xFFFFFFFF if a0 < 0 else 0x00000000
    xor   $t1, $a0, $t0         # t1 = a0 ^ mask
    subu  $t2, $t1, $t0         # t2 = |a0| as unsigned word (no overflow trap)

    li    $t3, 1                # t3 = digit count (zero -> one digit)
    li    $t4, 10               # t4 = current power-of-ten threshold
    li    $t6, 10               # t6 = constant 10 (loop guard)

p_probe_loop:
    sltu  $t5, $t2, $t4         # t5 = 1 while t2 < t4 (unsigned compare)
    bne   $t5, $zero, p_probe_done
    nop                         # explicit nop after control transfer

    addiu $t3, $t3, 1           # t2 >= t4 : one more decimal digit
    beq   $t3, $t6, p_probe_done
    nop                         # explicit nop after control transfer

    sll   $t5, $t4, 3           # 8 * t4
    sll   $t7, $t4, 1           # 2 * t4
    addu  $t4, $t5, $t7         # t4 = 10 * t4  (t4 <= 10^9, never overflows)
    b     p_probe_loop
    nop                         # explicit nop after control transfer

p_probe_done:
    move  $v0, $t3              # low 32 result bits
    jr    $ra
    nop                         # explicit nop after control transfer