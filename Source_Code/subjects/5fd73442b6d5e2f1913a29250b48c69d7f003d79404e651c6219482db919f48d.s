probe:
# ------------------------------------------------------------------
# probe($a0 = x, $a1 = y) -> $v0 = gcd(|x|, |y|)   (unsigned, low 32 bits)
# gcd(0,0) = 0.  Uses only caller-saved temporaries ($t0-$t9), so
# $s0-$s7, $fp and $gp are never touched.  $sp is restored to its
# entry value (8-byte aligned).
# ------------------------------------------------------------------

# ---- prologue: save caller return path, keep $sp 8-byte aligned ----
    addiu  $sp, $sp, -16
    sw     $ra, 12($sp)
    sw     $fp, 8($sp)

# ---- $t0 = |x| : branchless  (x ^ m) - m  where m = x >> 31 --------
    sra    $t1, $a0, 31
    xor    $t0, $a0, $t1
    subu   $t0, $t0, $t1

# ---- $t2 = |y| ----------------------------------------------------
    sra    $t3, $a1, 31
    xor    $t2, $a1, $t3
    subu   $t2, $t2, $t3

# ---- unsigned Euclidean algorithm ---------------------------------
# Invariant: answer is $t0 when $t2 == 0.
#   a = 0, b = 0  -> first test exits, returns 0   (gcd(0,0) = 0)
#   a = 0, b != 0 -> one step swaps, then returns b
#   b = 0         -> returns a
# ------------------------------------------------------------------
p_loop:
    beq    $t2, $zero, p_done
    nop
    divu   $t0, $t2            # unsigned: $t0 / $t2  ($t2 != 0 here)
    mfhi   $t4                 # $t4 = $t0 mod $t2
    move   $t0, $t2
    move   $t2, $t4
    j      p_loop
    nop

p_done:
    move   $v0, $t0            # low 32 result bits

# ---- epilogue: restore return path and stack ----------------------
    lw     $ra, 12($sp)
    lw     $fp, 8($sp)
    addiu  $sp, $sp, 16
    jr     $ra
    nop