probe:
    # Unsigned compare: x in $a0, y in $a1
    sltu $t0, $a0, $a1      # $t0 = 1 if x < y (unsigned)
    sltu $t1, $a1, $a0      # $t1 = 1 if x > y (unsigned)
    sub  $v0, $t1, $t0      # result = (x>y) - (x<y)  -> 1, 0, or -1
    jr   $ra                # return to caller
    nop                     # required delay-slot nop