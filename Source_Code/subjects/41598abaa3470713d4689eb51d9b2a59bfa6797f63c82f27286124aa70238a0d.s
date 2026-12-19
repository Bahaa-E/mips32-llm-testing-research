# ---------------------------------------------------------------
# probe: unsigned 32-bit word comparison
#   in :  $a0 = x ,  $a1 = y
#   out:  $v0 = -1 if x < y (unsigned)
#           0 if x == y
#           1 if x > y (unsigned)
#   clobbers: $t0, $t1  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte alignment untouched)
# ---------------------------------------------------------------
probe:
    sltu $t0, $a0, $a1          # t0 = 1 when x < y  (unsigned)
    sltu $t1, $a1, $a0          # t1 = 1 when x > y  (unsigned)
    sub  $v0, $t1, $t0          # 1 - 0 = 1 ; 0 - 0 = 0 ; 0 - 1 = -1
    jr   $ra                    # return to caller
    nop                         # delay slot filler