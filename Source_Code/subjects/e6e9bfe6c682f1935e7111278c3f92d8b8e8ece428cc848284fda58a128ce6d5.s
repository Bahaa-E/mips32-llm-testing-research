# ---------------------------------------------------------------
# probe: unsigned 32-bit comparison of two words
#
#   in :  $a0 = x      (32-bit unsigned word)
#         $a1 = y      (32-bit unsigned word)
#   out:  $v0 = -1  if x < y   (0xFFFFFFFF as low 32 bits)
#          $v0 =  0  if x == y
#          $v0 =  1  if x > y
#
#   clobbers: $t0, $t1  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp, $ra  (nothing is written)
#   stack: untouched, so the 8-byte alignment of $sp on entry
#          is exactly the alignment seen by the caller on exit.
# ---------------------------------------------------------------

probe:
        sltu    $t0, $a0, $a1         # $t0 = 1 when x < y  (unsigned)
        sltu    $t1, $a1, $a0         # $t1 = 1 when x > y  (unsigned)

        # Exactly one of $t0/$t1 can be set, so the difference is:
        #   x > y : 1 - 0 =  1
        #   x < y : 0 - 1 = -1  (0xFFFFFFFF, low 32 bits)
        #   x = y : 0 - 0 =  0
        subu    $v0, $t1, $t0         # low 32 result bits in $v0

        jr      $ra                   # return to caller
        nop                           # delay-slot filler after control transfer