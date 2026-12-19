probe:
# ------------------------------------------------------------------
# probe(x, lo, hi)  ->  clamp(x, lo, hi)   (inclusive, signed)
#
#   $a0 = x    : 32-bit word, signed value to be clamped
#   $a1 = lo   : 32-bit word, signed lower bound
#   $a2 = hi   : 32-bit word, signed upper bound   (lo <= hi)
#   $v0 = result : low 32 bits of the clamped value
#
# Register discipline:
#   Only the caller-saved scratch register $t0 is written, so
#   $s0-$s7, $fp and $gp are never disturbed.  $sp is never
#   modified, hence the 8-byte-aligned stack is left exactly as
#   found, and $ra is untouched so the caller's return path is
#   intact.  No I/O, no syscalls, no static data, no coprocessor.
#
# Control flow:
#   Every branch and the final jump are followed by an explicit
#   nop so the code is correct whether or not the simulator
#   executes branch delay slots.
# ------------------------------------------------------------------

    move   $v0, $a0              # candidate = x  (pseudo-op: addu $v0,$a0,$zero)

# ---- lower clamp: if (x < lo) x = lo -----------------------------
    slt    $t0, $v0, $a1         # $t0 = 1  <=>  x < lo   (signed compare)
    beq    $t0, $zero, p_have_lo # x >= lo : keep x
    nop                          # explicit filler after control transfer
    move   $v0, $a1              # x <  lo : raise to lo

p_have_lo:
# ---- upper clamp: if (hi < x) x = hi -----------------------------
    slt    $t0, $a2, $v0         # $t0 = 1  <=>  hi < x   (signed compare)
    beq    $t0, $zero, p_have_hi # x <= hi : keep x
    nop                          # explicit filler after control transfer
    move   $v0, $a2              # x >  hi : lower to hi

p_have_hi:
# ---- return: $v0 already holds the low 32 result bits ------------
    jr     $ra                   # return to caller ($ra unmodified)
    nop                          # explicit filler after control transfer