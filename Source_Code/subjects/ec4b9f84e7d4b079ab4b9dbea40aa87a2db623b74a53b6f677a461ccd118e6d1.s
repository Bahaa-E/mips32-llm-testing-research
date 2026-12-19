probe:
# ------------------------------------------------------------------
# probe(x, k) -> rotate_left(x, k)
#   $a0 = x   (32-bit word)
#   $a1 = k   (0 <= k <= 31)
#   $v0 = low 32 bits of the left rotation of x by k
#
# Clobbered: $v0, $t0, $t1, $t2  (all caller-saved)
# Preserved: $s0-$s7, $fp, $gp, $sp, $ra
#   The stack pointer is never modified, so the incoming 8-byte
#   alignment and the caller's frame are left exactly as found.
# ------------------------------------------------------------------

        beq     $a1, $zero, p_probe_zero    # k == 0 -> result is x unchanged
        nop                                 # branch delay slot

        addi    $t0, $zero, 32              # $t0 = 32
        sub     $t1, $t0, $a1               # $t1 = 32 - k   (in range 1..31)
        sllv    $v0, $a0, $a1               # $v0 = x << k
        srlv    $t2, $a0, $t1               # $t2 = x >> (32 - k)
        or      $v0, $v0, $t2               # $v0 = (x << k) | (x >> (32 - k))

        jr      $ra                         # return to caller
        nop                                 # branch delay slot

p_probe_zero:
        move    $v0, $a0                    # $v0 = x
        jr      $ra                         # return to caller
        nop                                 # branch delay slot