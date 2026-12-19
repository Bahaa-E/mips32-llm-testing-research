probe:
    addu  $sp, $sp, -8
    sw    $ra, 4($sp)
    jal   p_probe_body
    nop
    lw    $ra, 4($sp)
    addu  $sp, $sp, 8
    jr    $ra
    nop

p_probe_body:
    addu  $t0, $a0, $a1          # t0 = sum (low 32 bits)
    slt   $t1, $a0, $zero        # t1 = 1 if a0 < 0
    slt   $t2, $a1, $zero        # t2 = 1 if a1 < 0
    slt   $t3, $t0, $zero        # t3 = 1 if sum < 0
    beq   $t1, $t2, p_probe_same # branch if signs match
    nop
    j     p_probe_ret            # different signs: no overflow
    nop
p_probe_same:
    bne   $t1, $t3, p_probe_pos  # same input signs but result differs: overflow
    nop
p_probe_ret:
    addu  $v0, $t0, $zero        # return low 32 bits
    jr    $ra
    nop
p_probe_pos:
    li    $v0, 0x7FFFFFFF        # saturate to INT32_MAX
    jr    $ra
    nop