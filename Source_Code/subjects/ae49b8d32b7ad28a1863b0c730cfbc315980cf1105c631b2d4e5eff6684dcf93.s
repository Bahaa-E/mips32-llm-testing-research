# ------------------------------------------------------------------
# probe : rotate the 32-bit word in $a0 left by $a1 bit positions
#
#   in  : $a0 = x   (32-bit word)
#         $a1 = k   (0 <= k <= 31)
#   out : $v0 = ((x << k) | (x >> (32 - k)))   low 32 result bits
#
#   Only caller-saved temporaries $t0-$t3 are used.
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the
#   8-byte-aligned stack and the caller return path are restored
#   exactly as they were found (no frame is ever created).
# ------------------------------------------------------------------
probe:
        andi    $t0, $a1, 31         # t0 = k mod 32   (defensive mask)
        li      $t1, 32              # t1 = 32
        sub     $t1, $t1, $t0        # t1 = 32 - k
        andi    $t1, $t1, 31         # t1 = (32 - k) mod 32
                                     # k = 0 gives t1 = 0, so both
                                     # variable shifts are by 0 and
                                     # the OR simply yields x
        sllv    $v0, $a0, $t0        # v0 = x << k
        srlv    $t2, $a0, $t1        # t2 = x >> (32 - k)   (logical)
        or      $v0, $v0, $t2        # v0 = (x << k) | (x >> (32 - k))
        jr      $ra                  # return to caller
        nop                          # explicit delay-slot nop