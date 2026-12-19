probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)

    add     $t0, $a0, $a1
    sra     $v0, $t0, 31
    sra     $t0, $t0, 1
    addu    $v0, $v0, $t0

    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop