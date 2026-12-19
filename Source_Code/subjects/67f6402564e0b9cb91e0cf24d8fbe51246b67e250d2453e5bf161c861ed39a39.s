probe:
# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements of a word array.
#   $a0 = base address of the (read-only) word array
#   $a1 = element count, 0..16
#   returns in $v0 the low 32 bits of the count of indices i with
#   a[i+1] > a[i]  (signed comparison)
#
# Only caller-saved registers ($t0-$t5, $v0) are used, so $s0-$s7,
# $fp, $gp, $sp and $ra are left exactly as found; the 8-byte-aligned
# stack is never touched and the caller return path is the untouched
# $ra.  No memory is written.
# ------------------------------------------------------------------

    move    $v0, $zero          # $v0 = running count = 0
    slti    $t5, $a1, 2         # $t5 = 1 when length < 2 (no adjacent pairs)
    bne     $t5, $zero, p_probe_ret
    nop                         # explicit filler after control transfer

    move    $t0, $a0            # $t0 -> a[i]
    lw      $t1, 0($t0)         # $t1 = a[i]
    addi    $t2, $a1, -1        # $t2 = length-1 = number of comparisons

p_probe_loop:
    addi    $t0, $t0, 4         # step to a[i+1]
    lw      $t3, 0($t0)         # $t3 = a[i+1]
    slt     $t4, $t1, $t3       # $t4 = 1 iff a[i] < a[i+1] (strict rise)
    add     $v0, $v0, $t4       # accumulate rise (wraps naturally to 32 bits)
    move    $t1, $t3            # slide the window: a[i] <- a[i+1]
    addi    $t2, $t2, -1        # one comparison retired
    bne     $t2, $zero, p_probe_loop
    nop                         # explicit filler after control transfer

p_probe_ret:
    jr      $ra                 # return to caller; $sp and $ra unmodified
    nop                         # explicit filler after control transfer