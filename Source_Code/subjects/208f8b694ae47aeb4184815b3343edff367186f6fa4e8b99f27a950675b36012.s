# ---------------------------------------------------------------
# probe: unsigned 32-bit word comparison
#   $a0 = x, $a1 = y
#   returns in $v0:  -1 if x < y (unsigned)
#                     0 if x = y
#                     +1 if x > y (unsigned)
#   Clobbers: $t0, $t1 (caller-saved only)
#   Preserves: $s0-$s7, $fp, $gp, $ra, $sp (stack untouched,
#              therefore still 8-byte aligned on entry and exit)
# ---------------------------------------------------------------
probe:
        sltu    $t0, $a0, $a1        # $t0 = 1 when x < y  (unsigned)
        beq     $t0, $zero, p_notlt  # x >= y -> take other path
        nop                          # filled branch delay slot

        li      $v0, -1              # x < y
        j       p_ret                # done
        nop                          # filled jump delay slot

p_notlt:
        sltu    $t1, $a1, $a0        # $t1 = 1 when y < x, i.e. x > y
        beq     $t1, $zero, p_eq     # neither below -> equal
        nop                          # filled branch delay slot

        li      $v0, 1               # x > y
        j       p_ret                # done
        nop                          # filled jump delay slot

p_eq:
        li      $v0, 0               # x = y

p_ret:
        jr      $ra                  # return to caller
        nop                          # filled jump delay slot