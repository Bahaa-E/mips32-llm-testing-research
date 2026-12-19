probe:
    addu    $t0, $a0, $a1          # $t0 = x + y (low 32 bits)
    sra     $t1, $t0, 31           # $t1 = sign bit (0 or -1)
    and     $t0, $t0, $t1          # mask sign bit into sum
    addu    $t0, $t0, $t1          # add 1 if negative (round toward +inf)
    sra     $v0, $t0, 1            # arithmetic shift right = floor((x+y)/2)
    jr      $ra
    nop