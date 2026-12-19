# ------------------------------------------------------------------
# probe : unsigned 32-bit word comparison
#   in  : $a0 = x , $a1 = y
#   out : $v0 = -1 (x < y) , 0 (x == y) , +1 (x > y)   [low 32 bits]
#   clobbers : $t0, $t1 only (caller-saved)
#   preserves : $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment kept)
# ------------------------------------------------------------------
probe:
    sltu $t0, $a0, $a1          # $t0 = 1 iff x < y  (unsigned)
    bne  $t0, $zero, p_less     # x < y  -> return -1
    nop                         # branch delay slot

    sltu $t1, $a1, $a0          # $t1 = 1 iff x > y  (unsigned)
    bne  $t1, $zero, p_greater  # x > y  -> return +1
    nop                         # branch delay slot

    # ---- equal case: x == y ----
    li   $v0, 0                 # result 0
    jr   $ra                    # return to caller
    nop                         # delay slot (no stack was touched)

p_less:
    li   $v0, -1                # result 0xFFFFFFFF  (low 32 bits = -1)
    jr   $ra
    nop

p_greater:
    li   $v0, 1                 # result +1
    jr   $ra
    nop