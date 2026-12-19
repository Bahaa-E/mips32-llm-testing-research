probe:
# ---------------------------------------------------------------
# probe: 32-bit rotate-left of x by k bits
#   in :  $a0 = x   (32-bit word)
#         $a1 = k   (0 <= k <= 31)
#   out:  $v0 = ((x << k) | (x >> (32 - k)))  low 32 bits
#
#   clobbers only caller-saved $t0-$t5
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the
#   8-byte-aligned stack and the caller return path are intact
# ---------------------------------------------------------------

    li      $t0, 31             # $t0 = 0x0000001F  (mod-32 mask)
    and     $t1, $a1, $t0       # $t1 = k mod 32
    li      $t2, 32             # $t2 = 32
    sub     $t3, $t2, $t1       # $t3 = 32 - (k mod 32)
    and     $t3, $t3, $t0       # $t3 = (32 - k) mod 32  -> 0 when k == 0

    sllv    $t4, $a0, $t1       # $t4 = x << k
    srlv    $t5, $a0, $t3       # $t5 = x >> ((32 - k) mod 32)
    or      $v0, $t4, $t5       # $v0 = rotated result (k == 0 gives x | x = x)

    jr      $ra                 # return to caller
    nop                         # explicit nop after control transfer