probe:
    move    $v0, $a0
    slt     $t0, $v0, $a1
    beq     $t0, $zero, p_skip_lo
    nop
    move    $v0, $a1
p_skip_lo:
    sgt     $t0, $v0, $a2
    beq     $t0, $zero, p_done
    nop
    move    $v0, $a2
p_done:
    jr      $ra
    nop