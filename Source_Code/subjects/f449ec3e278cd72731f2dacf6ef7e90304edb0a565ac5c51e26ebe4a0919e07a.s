probe:
# ---------------------------------------------------------------------
# probe : unsigned 32-bit addition with carry-out
#
#   in   : $a0 = x   (32-bit unsigned word)
#          $a1 = y   (32-bit unsigned word)
#
#   out  : $v0 = low 32 result bits of (x + y)
#          $v1 = carry out of the sum, exactly 0 or 1
#
#   clobbers : $v0, $v1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, and $sp (kept 8-byte aligned)
#
#   carry rule: with an unsigned add, a wrap-around can only make the
#   32-bit sum strictly smaller than the addend x, so
#       carry = (sum <u x)
#   and sltu yields exactly 0 or 1.
# ---------------------------------------------------------------------
    subu    $sp, $sp, 8              # open a 2-word frame; $sp stays 8-byte aligned
    sw      $ra, 4($sp)              # save caller return path

    addu    $v0, $a0, $a1            # low 32 bits of x + y (wrap allowed, no trap)
    sltu    $v1, $v0, $a0            # carry out: 1 if unsigned sum wrapped, else 0

    lw      $ra, 4($sp)              # restore caller return path
    addu    $sp, $sp, 8              # close frame; $sp back to its entry value
    jr      $ra                      # return to caller
    nop                              # explicit delay-slot nop