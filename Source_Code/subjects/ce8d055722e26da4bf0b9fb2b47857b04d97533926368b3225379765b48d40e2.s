probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length, 0..16)
#   returns $v0 = (sum of positive(item) over all items) mod 2^32
#
# Supplied helper contract:  positive($a0 = item) -> $v0 = max(0,item)
#   called exactly once per item, item passed in $a0.
#
# Preserved: $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned $sp.
# Loop state lives in $s0-$s2 (callee-saved) because the helper may
# clobber any caller-saved register ($t0-$t9, $a0-$a3, $v0-$v1).
# ------------------------------------------------------------------
    subu  $sp, $sp, 16          # 16-byte frame: $sp stays 8-byte aligned
    sw    $ra, 12($sp)          # keep the caller return path
    sw    $s0, 8($sp)           # array cursor
    sw    $s1, 4($sp)           # items remaining
    sw    $s2, 0($sp)           # running sum (low 32 bits)

    move  $s0, $a0              # cursor over the read-only array
    move  $s1, $a1              # counter (0..16)
    li    $s2, 0                # sum starts at zero
    beq   $s1, $zero, p_done    # length 0: no helper calls, sum stays 0
    nop

p_loop:
    lw    $a0, 0($s0)           # signed item, one helper call per item
    jal   positive              # $v0 = max(0, item)
    nop
    addu  $s2, $s2, $v0         # accumulate, wrapping modulo 2^32
    addiu $s0, $s0, 4           # advance to the next word
    addiu $s1, $s1, -1          # one item fewer
    bne   $s1, $zero, p_loop    # repeat while items remain
    nop

p_done:
    move  $v0, $s2              # low 32 result bits
    lw    $s2, 0($sp)           # restore callee-saved registers
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)          # restore the caller return path
    addiu $sp, $sp, 16          # restore the 8-byte-aligned stack
    jr    $ra                   # return to the caller
    nop