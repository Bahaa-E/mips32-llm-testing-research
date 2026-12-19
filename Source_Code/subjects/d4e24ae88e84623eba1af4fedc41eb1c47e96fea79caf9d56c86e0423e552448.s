probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array, $a1 = length 0..16)
#   returns in $v0 the length (low 32 bits) of the longest
#   contiguous strictly increasing run; an empty array gives 0.
#
# Only caller-saved temporaries ($t0-$t9) are used, so $s0-$s7,
# $fp, $gp, $ra and the 8-byte-aligned $sp are left untouched.
# No memory is written, no syscalls, no static data.
# ------------------------------------------------------------------
    move   $t8, $zero            # best = 0
    blez   $a1, p_ret            # length <= 0 -> empty, answer 0
    nop
    lw     $t7, 0($a0)           # prev = a[0]
    addi   $t8, $zero, 1         # best = 1 (one element is a run)
    addi   $t2, $zero, 1         # cur  = 1
    addi   $t0, $a0, 4           # p = &a[1]
    addi   $t9, $a1, -1          # comparisons left = n - 1
p_loop:
    lw     $t1, 0($t0)           # cur = *p
    slt    $t3, $t7, $t1         # signed test: prev < cur ?
    beq    $t3, $zero, p_reset   # not strictly increasing -> restart
    nop
    addi   $t2, $t2, 1           # cur = cur + 1
    j      p_have
    nop
p_reset:
    addi   $t2, $zero, 1         # cur = 1
p_have:
    slt    $t3, $t8, $t2         # best < cur ?
    beq    $t3, $zero, p_next
    nop
    move   $t8, $t2              # best = cur
p_next:
    addi   $t0, $t0, 4           # advance to next element
    move   $t7, $t1              # prev = cur
    addi   $t9, $t9, -1          # one comparison done
    bne    $t9, $zero, p_loop
    nop
p_ret:
    move   $v0, $t8              # low 32 bits of the result
    jr     $ra                   # return to caller
    nop