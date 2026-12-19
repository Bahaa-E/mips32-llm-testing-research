probe:
    addiu $sp, $sp, -8
    sw    $ra, 4($sp)
    jal   p_clamp
    nop
    jr    $ra
    nop

p_clamp:
    # $a0 = x, $a1 = lo, $a2 = hi
    # Returns clamped value in $v0
    slt   $t0, $a0, $a1       # $t0 = 1 if x < lo
    beq   $t0, $zero, p_chk_hi
    nop
    move  $v0, $a1            # x < lo, return lo
    jr    $ra
    nop
p_chk_hi:
    sgt   $t1, $a0, $a2       # $t1 = 1 if x > hi
    beq   $t1, $zero, p_in_range
    nop
    move  $v0, $a2            # x > hi, return hi
    jr    $ra
    nop
p_in_range:
    move  $v0, $a0            # lo <= x <= hi, return x
    jr    $ra
    nop