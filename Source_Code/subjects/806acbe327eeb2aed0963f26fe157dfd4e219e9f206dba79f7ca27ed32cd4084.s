probe:
# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements.
#   $a0 = base address of word array (read-only)
#   $a1 = length, 0..16
#   returns in $v0 the low 32 bits of #{ i : a[i+1] > a[i] }
#
# Only caller-saved registers ($v0, $t0-$t7) are used, so $s0-$s7,
# $fp and $gp are untouched.  No stack traffic at all, therefore the
# caller's 8-byte-aligned stack frame is left exactly as found, and
# $ra is returned unmodified.
# ------------------------------------------------------------------
    move $v0, $zero          # result = 0
    slti $t0, $a1, 2         # length < 2 ?  (0 or 1 element: no pairs)
    bne  $t0, $zero, p_done
    nop
    move $t1, $zero          # i = 0
p_loop:
    sll  $t2, $t1, 2         # byte offset = i * 4
    add  $t3, $a0, $t2       # address of a[i]
    lw   $t4, 0($t3)         # a[i]
    lw   $t5, 4($t3)         # a[i+1]
    slt  $t6, $t4, $t5       # signed compare: a[i] < a[i+1]
    add  $v0, $v0, $t6       # accumulate 1 on a strict rise
    addi $t1, $t1, 1         # i++
    slt  $t7, $t1, $a1       # more pairs?  (i < length)
    bne  $t7, $zero, p_loop
    nop
p_done:
    jr   $ra                 # back to caller
    nop