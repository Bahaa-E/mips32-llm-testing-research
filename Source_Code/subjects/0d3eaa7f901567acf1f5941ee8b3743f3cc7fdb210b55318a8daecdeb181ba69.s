# ------------------------------------------------------------------
# probe: unsigned 32-bit comparison of two words
#
#   in :  $a0 = x        (32-bit unsigned word)
#         $a1 = y        (32-bit unsigned word)
#   out:  $v0 = -1  if x < y   (0xFFFFFFFF)
#          $v0 =  0  if x == y
#          $v0 =  1  if x > y
#
# Clobbers only caller-saved $t0, $t1 (plus the return value $v0).
# $s0-$s7, $fp, $gp are never written, so they need no saving.
# $sp is never modified, so the 8-byte stack alignment is intact on
# entry and on exit; $ra is returned unchanged through $v0's caller
# path via jr $ra.  No branches are used, so the only control
# transfer is the final jr, followed by an explicit nop.
# ------------------------------------------------------------------
probe:
    sltu    $t0, $a0, $a1        # t0 = 1 iff x < y  (unsigned compare)
    sltu    $t1, $a1, $a0        # t1 = 1 iff x > y  (unsigned compare)
    subu    $v0, $t1, $t0        # 1 - 0 = 1 ; 0 - 0 = 0 ; 0 - 1 = -1
    jr      $ra                  # return to caller
    nop                          # required delay-slot filler