# ---------------------------------------------------------------
# probe: count trailing zero bits of a 32-bit word
#   in :  $a0 = value (32-bit word)
#   out:  $v0 = number of low-order zero bits (32 when $a0 == 0)
#   clobbers: $t0, $t1 (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte alignment untouched),
#              $ra (return path restored via jr $ra)
# ---------------------------------------------------------------
probe:
    li      $v0, 0                    # running count of zero bits
    move    $t0, $a0                  # working copy of the argument
    beq     $t0, $zero, p_probe_zero  # all bits zero -> result 32
    nop                               # delay slot

p_probe_loop:                         # invariant: $t0 != 0
    andi    $t1, $t0, 1               # isolate lowest bit
    bne     $t1, $zero, p_probe_ret   # lowest bit set -> count complete
    nop                               # delay slot

    addiu   $v0, $v0, 1               # one more trailing zero
    srli    $t0, $t0, 1               # shift the zero out
    j       p_probe_loop              # repeat while $t0 stays non-zero
    nop                               # delay slot

p_probe_zero:                         # argument was exactly zero
    li      $v0, 32                   # no set bits at all

p_probe_ret:
    jr      $ra                       # no $s/$fp/$gp/$sp writes, nothing to restore
    nop                               # delay slot