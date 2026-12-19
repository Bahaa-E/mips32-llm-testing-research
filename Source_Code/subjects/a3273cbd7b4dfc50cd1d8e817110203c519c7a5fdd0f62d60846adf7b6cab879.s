probe:
# ------------------------------------------------------------------
# probe(x, k) -> $v0 = rotate_left_32(x, k)      0 <= k <= 31
#
#   in :  $a0 = x   (32-bit word)
#         $a1 = k   (rotate amount)
#   out:  $v0 = low 32 result bits
#
#   Clobbers only caller-saved $t0-$t2 (and consumes $a0/$a1).
#   $s0-$s7, $fp, $gp, $ra are never written, and no stack slot is
#   allocated, so the 8-byte-aligned stack pointer and the caller's
#   return path are left exactly as they were found.
#
#   rotate_left(x,k) = (x << k) | (x >> (32 - k))
# ------------------------------------------------------------------

    beq     $a1, $zero, p_zero    # k == 0 : identity rotation
    nop                           # explicit delay-slot nop

    addi    $t0, $zero, 32        # $t0 = 32
    sub     $t1, $t0, $a1         # $t1 = 32 - k  (right-shift count, 1..31)
    sllv    $v0, $a0, $a1         # $v0 = x << k
    srlv    $t2, $a0, $t1         # $t2 = x >> (32 - k)
    or      $v0, $v0, $t2         # $v0 = (x << k) | (x >> (32 - k))
    jr      $ra                   # return to caller
    nop                           # explicit delay-slot nop

p_zero:
    move    $v0, $a0              # $v0 = x  (rotating by 0 is a no-op)
    jr      $ra                   # return to caller
    nop                           # explicit delay-slot nop