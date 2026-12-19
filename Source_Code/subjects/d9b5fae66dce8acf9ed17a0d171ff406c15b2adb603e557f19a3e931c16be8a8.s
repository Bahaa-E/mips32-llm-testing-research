probe:
# ------------------------------------------------------------------
# probe -- trailing zero-bit count (ctz)
#
#   entry : $a0 = 32-bit word argument
#   exit  : $v0 = number of trailing (low-order) zero bits,
#                 32 when the argument is zero
#
#   clobbers : $t0, $t1  (caller-saved scratch only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp
#             (no stack traffic at all, so the 8-byte-aligned
#              stack pointer and the return path are untouched)
# ------------------------------------------------------------------

    move    $t0, $a0                    # $t0 = working copy of the word
    li      $v0, 32                     # default answer: no bits set
    beq     $t0, $zero, p_probe_ret     # word == 0 -> result is 32
    nop                                 # explicit filler after branch

p_probe_loop:
    andi    $t1, $t0, 1                 # isolate the current low bit
    bne     $t1, $zero, p_probe_ret     # low bit set -> count complete
    nop                                 # explicit filler after branch

    srli    $t0, $t0, 1                 # shift the trailing zero out
    subu    $v0, $v0, 1                 # one more trailing zero seen
    j       p_probe_loop                # continue scanning upward
    nop                                 # explicit filler after jump

p_probe_ret:
    jr      $ra                         # hand control back to caller
    nop                                 # explicit filler after jump