probe:
    # Preserve registers
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    # Implementation: Hamming weight using bit-manipulation (SWAR algorithm)
    # v0 = a0 - ((a0 >> 1) & 0x55555555)
    # v0 = (v0 & 0x33333333) + ((v0 >> 2) & 0x33333333)
    # v0 = (v0 + (v0 >> 4)) & 0x0F0F0F0F
    # v0 = (v0 * 0x01010101) >> 24

    move    $v0, $a0
    
    # v0 = v0 - ((v0 >> 1) & 0x55555555)
    srl     $t0, $v0, 1
    li      $t1, 0x55555555
    and     $t0, $t0, $t1
    subu    $v0, $v0, $t0

    # v0 = (v0 & 0x33333333) + ((v0 >> 2) & 0x33333333)
    li      $t1, 0x33333333
    and     $t0, $v0, $t1
    srl     $v0, $v0, 2
    and     $v0, $v0, $t1
    addu    $v0, $v0, $t0

    # v0 = (v0 + (v0 >> 4)) & 0x0F0F0F0F
    srl     $t0, $v0, 4
    addu    $v0, $v0, $t0
    li      $t1, 0x0F0F0F0F
    and     $v0, $v0, $t1

    # v0 = (v0 * 0x01010101) >> 24
    li      $t1, 0x01010101
    multu   $v0, $t1
    nop
    mfhi    $v0

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 32

    jr      $ra
    nop