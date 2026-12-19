# ---------------------------------------------------------------
# probe: return 1 in $v0 if the signed word array is nondecreasing,
#        otherwise return 0 in $v0.
#   $a0 = base address of read-only word array (may be unaligned-safe:
#         elements are 4-byte words)
#   $a1 = length, 0 .. 16
# Clobbers only caller-saved temporaries ($t0-$t5) and $v0.
# $s0-$s7, $fp, $gp, $sp and $ra are untouched, so the 8-byte
# aligned stack and the caller return path are preserved.
# ---------------------------------------------------------------
probe:
    li      $v0, 1                  # assume nondecreasing
    slti    $t0, $a1, 2             # length 0 or 1 -> trivially sorted
    bne     $t0, $zero, p_ret
    nop                             # delay slot

    move    $t1, $a0                # $t1 = pointer to current element
    addi    $t2, $a1, -1            # $t2 = number of comparisons left

p_loop:
    lw      $t3, 0($t1)             # current element
    lw      $t4, 4($t1)             # next element
    slt     $t5, $t4, $t3           # 1 if next < current (signed decrease)
    bne     $t5, $zero, p_fail      # out of order found
    nop                             # delay slot

    addi    $t1, $t1, 4             # advance one word
    addi    $t2, $t2, -1            # one fewer comparison
    bne     $t2, $zero, p_loop      # keep scanning
    nop                             # delay slot

p_ret:
    jr      $ra                     # return to caller
    nop                             # delay slot

p_fail:
    li      $v0, 0                  # not nondecreasing
    jr      $ra                     # return to caller
    nop                             # delay slot