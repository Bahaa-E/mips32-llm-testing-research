probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_floor_half
    nop
    move    $v0, $v1
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop

p_floor_half:
    # Detect overflow: same sign but result differs means overflow
    add     $t0, $a0, $a1
    xori    $t1, $t0, $a0
    xori    $t2, $a0, $a1
    and     $t1, $t1, $t2
    sra     $t1, $t1, 31
    bne     $t1, $zero, p_overflow
    nop

    # No overflow: arithmetic right shift by 1 gives floor(x+y)/2
    sra     $v1, $t0, 1
    jr      $ra
    nop

p_overflow:
    # Overflow occurred: use 33-bit arithmetic via shifts
    # Compute floor((x+y)/2) without overflow
    # floor(x/2) + floor(y/2) + (x&1 & y&1)
    sra     $t3, $a0, 1
    sra     $t4, $a1, 1
    and     $t5, $a0, 1
    and     $t6, $a1, 1
    and     $t5, $t5, $t6
    add     $v1, $t3, $t4
    add     $v1, $v1, $t5
    jr      $ra
    nop