probe:
    sltu $t0, $a0, $a1      # $t0 = 1 if x < y (unsigned), else 0
    sltu $t1, $a1, $a0      # $t1 = 1 if y < x (unsigned), else 0
    subu $v0, $t1, $t0      # $v0 = -1 if x<y, 0 if x==y, 1 if x>y
    jr   $ra                # return to caller
    nop                     # delay-slot nop after control transfer