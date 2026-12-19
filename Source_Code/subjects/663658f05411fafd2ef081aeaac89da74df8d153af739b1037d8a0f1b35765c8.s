# ------------------------------------------------------------------
# probe: three-way unsigned comparison of two 32-bit words
#   in : $a0 = x , $a1 = y
#   out: $v0 = -1  if x < y  (unsigned)
#             0  if x = y
#            +1  if x > y
#   clobbers: $t0, $t1, $v0  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8              # open an 8-byte frame (keeps $sp doubleword aligned)
        sw      $ra, 4($sp)               # save the caller return path

        # ---- unsigned compare: sltu is the only unsigned set-on-less ----
        sltu    $t0, $a0, $a1             # $t0 = 1 when x < y  (unsigned)
        sltu    $t1, $a1, $a0             # $t1 = 1 when y < x  (unsigned)

        li      $v0, 0                    # default result: equal
        beq     $t0, $zero, p_.probe_not_less
        nop                               # branch delay slot

        addiu   $v0, $zero, -1            # x < y  ->  0xFFFFFFFF = -1
        j       p_.probe_exit
        nop                               # jump delay slot

p_.probe_not_less:
        beq     $t1, $zero, p_.probe_exit # neither less-than: x == y -> 0
        nop                               # branch delay slot

        addiu   $v0, $zero, 1             # x > y  ->  +1

p_.probe_exit:
        lw      $ra, 4($sp)               # restore the caller return path
        addiu   $sp, $sp, 8               # close the frame, $sp back to 8-byte alignment
        jr      $ra                       # tail back to caller
        nop                               # jump-register delay slot