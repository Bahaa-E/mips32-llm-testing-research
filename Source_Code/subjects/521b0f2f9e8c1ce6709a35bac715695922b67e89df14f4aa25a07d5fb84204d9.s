probe:
# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements of a word array.
#   $a0 = base address of read-only word array (never written)
#   $a1 = element count, 0..16
#   $v0 = low 32 bits of the number of indices i with a[i+1] > a[i]
#
# Only caller-saved temporaries ($t0-$t7) and $v0 are touched.
# $s0-$s7, $fp, $gp, $sp and $ra are left exactly as received, so the
# 8-byte-aligned stack and the caller return path are preserved.
# No stack frame is needed: the loop is register driven.
# ------------------------------------------------------------------

        li      $v0, 0                        # result accumulator = 0
        slti    $t0, $a1, 2                   # n < 2 ?  (no adjacent pair)
        bne     $t0, $zero, p_done            # yes -> answer is 0
        nop                                   # branch delay slot

        sll     $t1, $a1, 2                   # byte span = n * 4
        add     $t2, $a0, $t1                 # end pointer (one past last word)
        addiu   $t3, $a0, 4                   # walk pointer, starts at &a[1]

p_loop:
        lw      $t4, 0($t3)                   # cur  = a[i]
        lw      $t5, -4($t3)                  # prev = a[i-1]
        slt     $t6, $t5, $t4                 # signed strict rise? 1/0
        add     $v0, $v0, $t6                 # accumulate the indicator
        addiu   $t3, $t3, 4                   # advance to next pair
        bne     $t3, $t2, p_loop              # stop when prev == a[n-1]
        nop                                   # branch delay slot

p_done:
        jr      $ra                           # hand control back to caller
        nop                                   # branch delay slot