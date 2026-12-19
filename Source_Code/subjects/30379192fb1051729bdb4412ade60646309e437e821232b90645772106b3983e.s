probe:
    addu    $v0, $a0, $a1
    xor     $t0, $v0, $a0
    xor     $t1, $v0, $a1
    and     $t2, $t0, $t1
    sra     $t3, $t2, 31
    addu    $v0, $v0, $t3
    jr      $ra
    nop