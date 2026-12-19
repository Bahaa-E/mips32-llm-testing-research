probe:
# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements.
#   $a0 = base address of read-only word array (never written)
#   $a1 = length n, 0 <= n <= 16
#   returns low 32 bits of the count in $v0
#
# Count = |{ i : 0 <= i <= n-2 and a[i+1] > a[i] }|   (signed compare)
#
# Only caller-saved temporaries ($t0-$t6, $v0) are used, so
# $s0-$s7, $fp and $gp are preserved by construction.
# $sp is never modified, so the 8-byte-aligned stack is restored
# automatically; $ra is used only for the return.
# ------------------------------------------------------------------

    li      $v0, 0                  # count = 0
    li      $t0, 1                  # i = 1  (compare a[i] with a[i-1])

p_probe_loop:
    slt     $t1, $t0, $a1           # $t1 = (i < n) ?
    beq     $t1, $zero, p_probe_end # n == 0 or n == 1 -> nothing to count
    nop

    sll     $t2, $t0, 2             # $t2 = 4*i  (word offset)
    add     $t3, $a0, $t2           # $t3 = &a[i]
    lw      $t4, 0($t3)             # $t4 = a[i]
    lw      $t5, -4($t3)            # $t5 = a[i-1]

    slt     $t6, $t5, $t4           # signed: $t6 = (a[i-1] < a[i]) ?
    beq     $t6, $zero, p_probe_next
    nop
    addi    $v0, $v0, 1             # strict rise found

p_probe_next:
    addi    $t0, $t0, 1             # i++
    j       p_probe_loop
    nop

p_probe_end:
    jr      $ra                     # return to caller ($sp untouched)
    nop