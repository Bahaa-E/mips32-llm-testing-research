probe:
    addu    $t0, $a0, $a1          # $t0 = x + y (low 32 bits, wraps)
    nop
    sra     $t1, $t0, 1            # $t1 = $t0 >> 1 (arithmetic, floor for negatives)
    nop
    move    $v0, $t1               # return result
    nop
    jr      $ra
    nop