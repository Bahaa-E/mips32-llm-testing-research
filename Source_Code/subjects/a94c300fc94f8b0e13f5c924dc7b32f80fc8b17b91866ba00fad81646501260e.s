probe:
# $a0 = x (32-bit signed word).  Returns in $v0 the number of decimal
# digits of |x| (zero counts as one digit).  Only caller-saved $t0-$t5
# are used, so $s0-$s7, $fp, $gp, $ra and $sp are left untouched.

    bge   $a0, $zero, p_have_abs        # x >= 0 ?
    nop
    subu  $v0, $zero, $a0               # magnitude = -x (0x80000000 -> 0x80000000)
    j     p_count
    nop
p_have_abs:
    move  $v0, $a0                      # magnitude = x

p_count:
    li    $t0, 1                        # digit count, starts at 1 (covers 0..9)
    li    $t1, 10                       # current power-of-ten threshold
    li    $t3, 1000000000               # largest threshold representable

p_loop:
    sltu  $t2, $v0, $t1                 # magnitude < threshold ?
    bne   $t2, $zero, p_done            # yes -> stop, count is final
    nop
    addiu $t0, $t0, 1                   # magnitude >= threshold -> one more digit
    sltu  $t2, $t1, $t3                 # threshold < 1000000000 ?
    beq   $t2, $zero, p_done            # threshold already 1000000000 -> stop
    nop
    sll   $t4, $t1, 3                   # threshold * 8
    sll   $t5, $t1, 1                   # threshold * 2
    addu  $t1, $t4, $t5                 # threshold * 10 (no multiply needed)
    j     p_loop
    nop

p_done:
    move  $v0, $t0                      # low 32 result bits
    jr    $ra                           # caller return path, stack unchanged
    nop