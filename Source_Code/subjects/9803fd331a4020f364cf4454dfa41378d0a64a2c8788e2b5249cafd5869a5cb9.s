# =================================================================
# probe  --  clamp a 32-bit word into the inclusive range [lo,hi]
#
#   in :  $a0 = x      (32-bit word, signed compare)
#         $a1 = lo     (lo <= hi, signed)
#         $a2 = hi
#   out:  $v0 = low 32 bits of clamp(x, lo, hi)
#
#   clobbers : $t0 only (caller-saved scratch)
#   preserves: $s0-$s7, $fp, $gp, $ra, and $sp (never touched, so the
#              8-byte stack alignment of the caller is left intact)
#   no syscalls, no I/O, no static data, no coprocessor use
# =================================================================
probe:
        move    $v0, $a0              # tentative result = x
        slt     $t0, $a0, $a1         # $t0 = 1  <=>  x < lo   (signed)
        bne     $t0, $zero, p_.lo     # below the range -> clamp to lo
        nop                           # branch delay slot
        slt     $t0, $a2, $a0         # $t0 = 1  <=>  hi < x   (signed)
        bne     $t0, $zero, p_.hi     # above the range -> clamp to hi
        nop                           # branch delay slot
        j       p_.out                # x already inside [lo,hi]
        nop                           # jump delay slot

p_.lo:
        move    $v0, $a1              # result = lo
        j       p_.out
        nop                           # jump delay slot

p_.hi:
        move    $v0, $a2              # result = hi

p_.out:
        jr      $ra                   # return through the saved link
        nop                           # jump delay slot