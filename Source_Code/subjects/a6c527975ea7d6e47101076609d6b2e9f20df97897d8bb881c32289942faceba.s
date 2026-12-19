probe:
# ------------------------------------------------------------------
# probe(x, k) -> $v0 = rotate_left_32(x, k),  0 <= k <= 31
#   $a0 = x (32-bit word)
#   $a1 = k (0..31)
#   $v0 = result (low 32 bits)
#
# Only caller-saved temporaries ($t0-$t3) are used, so $s0-$s7,
# $fp and $gp are preserved by construction.  $sp is never modified,
# hence the 8-byte-aligned stack and the caller return path
# ($ra) are left exactly as they were found.
# ------------------------------------------------------------------

    andi    $t0, $a1, 0x001F      # k = k mod 32 (defensive normalisation)
    addiu   $t1, $zero, 32        # $t1 = 32
    subu    $t2, $t1, $t0         # $t2 = n = 32 - k
    beq     $t0, $zero, p_.ret_x  # k == 0 -> rotation is the identity
    nop

    sllv    $v0, $a0, $t0         # hi = x << k
    nop
    srlv    $t3, $a0, $t2         # lo = x >> (32 - k)
    nop
    or      $v0, $v0, $t3         # result = hi | lo
    jr      $ra                   # return to caller
    nop

p_.ret_x:
    move    $v0, $a0              # result = x  (no rotation)
    jr      $ra                   # return to caller
    nop