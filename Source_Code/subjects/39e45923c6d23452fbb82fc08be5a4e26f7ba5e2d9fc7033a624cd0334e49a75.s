probe:
# ------------------------------------------------------------------
# probe : 32-bit left rotate
#   in   : $a0 = x  (32-bit word)
#          $a1 = k  (0 <= k <= 31)
#   out  : $v0 = rotate_left(x, k)   (low 32 result bits)
#   clobbers : $v0, $v1, $t0, $t1   (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra
#   stack    : $sp is never written, so the caller's 8-byte-aligned
#              frame and the return path are left exactly as found
# ------------------------------------------------------------------
        andi    $t0, $a1, 0x001F       # $t0 = k mod 32 (defensive clamp)
        beq     $t0, $zero, p_zero     # k == 0 : result is just x
        nop                            # delay slot

        li      $t1, 32                # $t1 = 32
        sub     $t1, $t1, $t0          # $t1 = 32 - k   (1..31)
        sllv    $v0, $a0, $t0          # $v0 = x << k        (high bits)
        srlv    $v1, $a0, $t1          # $v1 = x >> (32 - k) (low bits)
        or      $v0, $v0, $v1          # $v0 = (x << k) | (x >> (32-k))
        jr      $ra                    # return to caller
        nop                            # delay slot

p_zero:
        move    $v0, $a0               # rotate by 0 is the identity
        jr      $ra                    # return to caller
        nop                            # delay slot