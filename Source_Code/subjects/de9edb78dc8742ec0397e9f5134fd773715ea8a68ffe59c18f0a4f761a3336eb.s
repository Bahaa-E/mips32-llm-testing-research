probe:
# ------------------------------------------------------------------
# probe(a0, a1, a2) -> v0 = signed median of the three 32-bit words
#
# Leaf routine: no calls, no stack traffic, so $sp (8-byte aligned),
# $ra, $s0-$s7, $fp and $gp are all left untouched.
# Only caller-saved temporaries $t0-$t5 and $v0 are used.
#
# Identity used (exact over the integers, hence valid mod 2^32):
#     median = a + b + c - min - max
# Comparisons are signed (slt), matching the "signed median" spec.
# ------------------------------------------------------------------

    move  $t0, $a0              # t0 = a
    move  $t1, $a1              # t1 = b
    move  $t2, $a2              # t2 = c

# ---- running minimum in $t3 ----
    move  $t3, $t0              # min = a
    slt   $t5, $t1, $t3         # t5 = (b < min) ?
    beq   $t5, $zero, p_min_c
     nop
    move  $t3, $t1              # min = b
p_min_c:
    slt   $t5, $t2, $t3         # t5 = (c < min) ?
    beq   $t5, $zero, p_max_a
     nop
    move  $t3, $t2              # min = c

# ---- running maximum in $t4 ----
p_max_a:
    move  $t4, $t0              # max = a
    slt   $t5, $t4, $t1         # t5 = (max < b) ?
    beq   $t5, $zero, p_max_c
     nop
    move  $t4, $t1              # max = b
p_max_c:
    slt   $t5, $t4, $t2         # t5 = (max < c) ?
    beq   $t5, $zero, p_sum
     nop
    move  $t4, $t2              # max = c

# ---- v0 = a + b + c - min - max (low 32 bits) ----
p_sum:
    addu  $v0, $t0, $t1
    addu  $v0, $v0, $t2
    subu  $v0, $v0, $t3
    subu  $v0, $v0, $t4

    jr    $ra                   # return to caller
     nop