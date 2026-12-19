probe:
# ------------------------------------------------------------------
# probe : array sum modulo 2^32
#   in  : $a0 = base address of read-only word array
#         $a1 = element count, 0 <= $a1 <= 16
#   out : $v0 = low 32 bits of the sum
#   uses: $t0, $t1, $t2 only (caller-saved scratch)
#   keeps: $s0-$s7, $fp, $gp, $ra, and $sp untouched, so the
#          8-byte-aligned stack and the caller return path are
#          automatically preserved (no frame is ever created).
#   note : unsigned addu wraps naturally, which is exactly
#          "sum modulo 2^32"; element signedness is irrelevant
#          because only the 32-bit patterns are accumulated.
# ------------------------------------------------------------------
    move    $v0, $zero          # accumulator = 0
    blez    $a1, p_probe_ret    # length 0 (or bad) -> result 0
    nop                         # branch delay slot

    move    $t0, $a0            # $t0 = cursor into the array
    move    $t1, $a1            # $t1 = remaining element count

p_probe_loop:
    lw      $t2, 0($t0)         # load current element
    addu    $v0, $v0, $t2       # accumulate low 32 bits (wraps mod 2^32)
    addiu   $t0, $t0, 4         # advance to next word
    addiu   $t1, $t1, -1        # one element consumed
    bnez    $t1, p_probe_loop   # repeat while count != 0
    nop                         # branch delay slot

p_probe_ret:
    jr      $ra                 # return to caller
    nop                         # branch delay slot